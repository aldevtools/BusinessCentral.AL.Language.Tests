// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 78328-78343 (GWH Kind, GWH X, GWH D, GWH V, GWH U, GWH Order Card,
//   GWH Invoice Card, GWH Credit Memo Card, GWH Return Order Card, GWH Mode, GWH Preview, GWH YesNo, GWH GL Post, GWH Inv Post,
//   GWH Inner Post, GWH Tests)
// Probe: from al-runner issue 8970 (runner pull request 9789). Follow-up of ConsistentGuardedRunWriteKinds.al, which measures the
//   write kinds on locals of a writer codeunit only. Here the same write kinds run during a guarded Codeunit.Run with
//   Consistent(false) on the holders Microsoft's purchase posting uses: Rec inside a table procedure, globals of a codeunit the run
//   codeunit holds (the codeunit 12 shape, the marker variable itself included), globals of a second held codeunit (the
//   Inventory Posting To G/L shape); each with and without a database write (Insert, Modify) on the same variable afterwards; and
//   the Order, Invoice, Credit Memo and Return Order cards.
// Area: the cells (the run under asserterror; then a Commit in the caller; then the durable rows):
//   - Paths as in ConsistentGuardedRunWriteKinds.al. Preview = the card opened by Page.Run under Trap, its Preview action -> the
//     Yes/No codeunit (binds itself) -> the preview codeunit, whose [CommitBehavior(CommitBehavior::Error)] procedure raises an
//     event -> the bound subscriber copies the record and runs GWH Inner Post guarded (Result := InnerPost.Run(D)); then the
//     preview codeunit logs the result and the rows of GWH V and GWH U it sees, lifts GWH X with a new variable and raises
//     Error('END'). Post = the card opened with OpenEdit and GoToRecord; its Post action calls the table procedure SendToPosting
//     of GWH D (Codeunit.Run(.., Rec) guarded, no CommitBehavior), which logs the same and raises Error('END').
//   - The mark: GWH GL Post (held in a global of GWH Inner Post) holds GlobalV; mf = GlobalV.Consistent(false), ml =
//     GlobalV.Consistent(true). Arms: HeldErr = <p>,mf,<b>,mf,<a>,err; LiftedErr = <p>,mf,<b>,ml,<a>,err; HeldEnd = <p>,mf,<b>,mf,<a>;
//     LiftedEnd = <p>,mf,<b>,ml,<a>. The Err arms start with startx (Preview: insert a GWH X row and Consistent(false) on a local)
//     or Commit (Post). err = Error('inner failed').
//   - <p>, <b>, <a>: write kinds before the first mark, between the marks, after the last Consistent call.
//   - Holders (the variable the write kind changes): TableRecLocalV / U = Rec of a table procedure (WriteKind) called on a local
//     of GWH Inner Post; TableRecGlobalV / U = the same on a global of GWH GL Post; TableRecMarker = the same on GlobalV (the
//     marking variable); GlobalMarker = GlobalV changed directly in GWH GL Post; GlobalV / GlobalU = two more globals of GWH GL
//     Post changed directly; DeepGlobalV / U = globals of GWH Inv Post (held in a global of GWH Inner Post) changed directly.
//   - Write kinds (on the holder variable T): Assign (Get, Mark, Other := T, MarkedOnly counts, T := Other, the GetPurchaseHeader
//     shape Saved := T; ReadIsolation; Get; T := Saved), AssignTemp (temp TA := T, Insert, Modify, T := TA), Round (a line record
//     by value into IncrAmount(Line, var T), T.Qty += 2, line rounding), VarWriteBack (a var and a by-value procedure),
//     Evaluate (Name, Amount, Qty, Id, a failing Evaluate), RecRef (Open, FindFirst, SetTable(T); GetTable(T), FieldRef value,
//     SetTable(T)), Transfer (T.TransferFields from the other table), ClearInit (SetRange, Clear(T); Get, Init).
//   - Mem: the write kind only. Db: then on the same variable T.Id := 1000 + 100 * holder + 10 * kind + position, Insert,
//     Amount += 1, Modify.
//   - Cells: WH_<Path>_<Holder>_<Mem|Db>_<Arm> (every kind on one holder; the write log is read), WH_<Path>_Kind<Kind>_<Mem|Db>_<Arm>
//     (one kind on every holder), WH_<Path>_<Page>_None_<Arm> (control) and WH_<Path>_<Page>_AllDb_<Arm> (every kind on every
//     holder with the database writes) for the Order, Invoice, Credit Memo and Return Order cards.
// What BC did (the same on 27.5, 28.5 and 29.0):
//   - No write kind changes the run's end, on any holder, at any position, with or without the database writes, on both paths
//     and on all four cards: every cell gives the result of its arm's None control. HeldErr and LiftedErr: run=No, text 'inner
//     failed', code Dialog, every database write of the run is rolled back (after v=1 u=1); the caller sees END
//     (TestWrapped:Dialog). HeldEnd: the run raises past the guard: "The transaction cannot be completed because it will cause
//     inconsistencies in the GWH V table. ..." (TestWrapped:CSide, no run= log line), nothing of the run stays.
//     LiftedEnd: run=Yes, empty last error.
//   - LiftedEnd with database writes: the run's rows stay after the run, also on the Preview path inside
//     [CommitBehavior(CommitBehavior::Error)]: the caller's asserterror does not undo them and they are durable (v=25 per V
//     holder, u=25 per U holder, v=19 u=13 per kind, v=145 u=97 for AllDb). Every Insert and Modify works, on the marker variable
//     too, while the mark is held (between mf and mf/ml) and after it.
//   - The card changes only the argument's filter (g2=[Doc Kind: Order | Invoice | Credit Memo | Return Order], count 1; Invoice 2).
//   - The written values are the same in every arm and path (write log), per holder:
//     Assign: r=<v1|u1> o=as<pos> rm=1 om=0 r2=as<pos> gph=hdr<pos> (a mark does not travel with :=; GetPurchaseHeader keeps memory).
//     AssignTemp: T := TA (temporary into non-temporary) gives T the temporary row's values and T stays non-temporary (rt=No).
//     Round: line 3.33 (V) / 6.67 (U); the total is T: on a local Rec 10/2 (V), 20/2 (U); on globals it keeps the Amount the
//       kind before left in T (20/2 V, 40/2 U; with Db 21/2 and 41/2).
//     VarWriteBack: wb<pos>, Amount + 1 (the by-value change does not come back). Evaluate: 7/ev<pos>/12/3, 'bad' = No.
//     RecRef: SetTable after Open/FindFirst gives the database row (v1/u1), after GetTable and a FieldRef value rr<pos>.
//     Transfer: every same-numbered field incl. the key (1/u1/20 into V, 1/v1/10 into U).
//     ClearInit: Clear empties fields and filters (0//[]), Init keeps the key (1//0).
//     Db: db=<key>/<Amount after Modify>.
// local object: the tests must commit (a guarded Codeunit.Run commits), and the preview flow is the code under test.
// BC versions: 27.5, 28.5, 29.0

enum 78328 "GWH Kind"
{
    Extensible = false;

    value(0; Quote) { }
    value(1; Order) { }
    value(2; Invoice) { }
    value(3; "Credit Memo") { }
    value(4; "Return Order") { }
}

// The preview state table: startx marks it from a local; the preview codeunit lifts it after the run.
table 78329 "GWH X"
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

table 78330 "GWH D"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Kind"; Enum "GWH Kind") { }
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
        Mode: Codeunit "GWH Mode";
        RecRef: RecordRef;
        Ok: Boolean;
    begin
        Ok := Codeunit.Run(Codeunit::"GWH Inner Post", Rec);
        Mode.RunLog('run=' + Format(Ok));
        Mode.RunLog('text=' + GetLastErrorText());
        Mode.RunLog('code=' + GetLastErrorCode());
        RecRef.GetTable(Rec);
        Mode.RunLog('arg ' + Mode.Describe(RecRef) + ' name=' + Rec.Name);
        Mode.RunLog(Mode.Rows());
        ClearLastError();
        Error('END');
    end;
}

// The marked table (the entry table): only GlobalV of GWH GL Post calls Consistent on it.
table 78331 "GWH V"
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

    // The write kinds on Rec inside a table procedure; DbId <> 0: then Insert and Modify on Rec.
    procedure WriteKind(Kind: Text; Pos: Text; DbId: Integer): Text
    var
        Other: Record "GWH V";
        Saved: Record "GWH V";
        TA: Record "GWH V" temporary;
        O: Record "GWH U";
        RecRef: RecordRef;
        RecRef2: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        case Kind of
            'assign':
                begin
                    Rec.Get(1);
                    Rec.Mark(true);
                    Other := Rec;
                    Other.Name := 'as' + Pos;
                    Result := 'r=' + Rec.Name + ' o=' + Other.Name;
                    Rec.MarkedOnly(true);
                    Other.MarkedOnly(true);
                    Result += ' rm=' + Format(Rec.Count()) + ' om=' + Format(Other.Count());
                    Rec.MarkedOnly(false);
                    Other.MarkedOnly(false);
                    Rec := Other;
                    Result += ' r2=' + Rec.Name;
                    Rec.Name := 'hdr' + Pos;
                    Saved := Rec;
                    Rec.ReadIsolation := IsolationLevel::ReadCommitted;
                    Rec.Get(1);
                    Rec := Saved;
                    Result += ' gph=' + Rec.Name;
                end;
            'assigntemp':
                begin
                    Rec.Get(1);
                    TA := Rec;
                    TA.Insert();
                    TA.Name := 'ta' + Pos;
                    TA.Modify();
                    Rec := TA;
                    Result := 'r=' + Rec.Name + ' rt=' + Format(Rec.IsTemporary()) + ' ta=' + Format(TA.Count());
                end;
            'round':
                begin
                    Other.Get(1);
                    IncrAmountV(Other, Rec);
                    Rec.Qty += 2;
                    Saved := Other;
                    Other.Amount := Round(Other.Amount / 3, 0.01);
                    Result := 'line=' + Format(Other.Amount) + ' total=' + Format(Rec.Amount) + '/' + Format(Rec.Qty) + ' saved=' + Format(Saved.Amount);
                end;
            'varwriteback':
                begin
                    Rec.Get(1);
                    ChangeVarV(Rec, Pos);
                    ChangeValV(Rec, Pos);
                    Result := 'r=' + Rec.Name + '/' + Format(Rec.Amount);
                end;
            'evaluate':
                begin
                    Rec.Get(1);
                    Evaluate(Rec.Name, 'ev' + Pos);
                    Evaluate(Rec.Amount, '12');
                    Evaluate(Rec.Qty, '3');
                    Evaluate(Rec.Id, '7');
                    Ok := Evaluate(Rec.Amount, 'bad');
                    Result := 'r=' + Format(Rec.Id) + '/' + Rec.Name + '/' + Format(Rec.Amount) + '/' + Format(Rec.Qty) + ' ok=' + Format(Ok);
                end;
            'recref':
                begin
                    RecRef2.Open(Database::"GWH V");
                    RecRef2.FindFirst();
                    RecRef2.SetTable(Rec);
                    Result := 'open=' + Rec.Name;
                    RecRef.GetTable(Rec);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 'rr' + Pos;
                    RecRef.SetTable(Rec);
                    Result += ' set=' + Rec.Name;
                end;
            'transfer':
                begin
                    O.Get(1);
                    Rec.TransferFields(O);
                    Result := 'r=' + Format(Rec.Id) + '/' + Rec.Name + '/' + Format(Rec.Amount);
                end;
            'clearinit':
                begin
                    Rec.Get(1);
                    Rec.SetRange(Id, 1);
                    Clear(Rec);
                    Result := 'clear=' + Format(Rec.Id) + '/' + Rec.Name + '/[' + Rec.GetFilters() + ']';
                    Rec.Get(1);
                    Rec.Name := 'ci' + Pos;
                    Rec.Init();
                    Result += ' init=' + Format(Rec.Id) + '/' + Rec.Name + '/' + Format(Rec.Amount);
                end;
        end;
        if DbId <> 0 then begin
            Rec.Id := DbId;
            Rec.Name := 'db';
            Rec.Insert();
            Rec.Amount += 1;
            Rec.Modify();
            Result += ' db=' + Format(Rec.Id) + '/' + Format(Rec.Amount);
        end;
        exit(Result);
    end;

    local procedure IncrAmountV(Line: Record "GWH V"; var Total: Record "GWH V")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
    end;

    local procedure ChangeVarV(var Target: Record "GWH V"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeValV(Target: Record "GWH V"; Pos: Text)
    begin
        Target.Name := 'val' + Pos;
    end;
}

// The never-marked buffer table (the shape of Purchase Line): the same fields as GWH V.
table 78332 "GWH U"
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

    // The write kinds on Rec inside a table procedure; DbId <> 0: then Insert and Modify on Rec.
    procedure WriteKind(Kind: Text; Pos: Text; DbId: Integer): Text
    var
        Other: Record "GWH U";
        Saved: Record "GWH U";
        TA: Record "GWH U" temporary;
        O: Record "GWH V";
        RecRef: RecordRef;
        RecRef2: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        case Kind of
            'assign':
                begin
                    Rec.Get(1);
                    Rec.Mark(true);
                    Other := Rec;
                    Other.Name := 'as' + Pos;
                    Result := 'r=' + Rec.Name + ' o=' + Other.Name;
                    Rec.MarkedOnly(true);
                    Other.MarkedOnly(true);
                    Result += ' rm=' + Format(Rec.Count()) + ' om=' + Format(Other.Count());
                    Rec.MarkedOnly(false);
                    Other.MarkedOnly(false);
                    Rec := Other;
                    Result += ' r2=' + Rec.Name;
                    Rec.Name := 'hdr' + Pos;
                    Saved := Rec;
                    Rec.ReadIsolation := IsolationLevel::ReadCommitted;
                    Rec.Get(1);
                    Rec := Saved;
                    Result += ' gph=' + Rec.Name;
                end;
            'assigntemp':
                begin
                    Rec.Get(1);
                    TA := Rec;
                    TA.Insert();
                    TA.Name := 'ta' + Pos;
                    TA.Modify();
                    Rec := TA;
                    Result := 'r=' + Rec.Name + ' rt=' + Format(Rec.IsTemporary()) + ' ta=' + Format(TA.Count());
                end;
            'round':
                begin
                    Other.Get(1);
                    IncrAmountU(Other, Rec);
                    Rec.Qty += 2;
                    Saved := Other;
                    Other.Amount := Round(Other.Amount / 3, 0.01);
                    Result := 'line=' + Format(Other.Amount) + ' total=' + Format(Rec.Amount) + '/' + Format(Rec.Qty) + ' saved=' + Format(Saved.Amount);
                end;
            'varwriteback':
                begin
                    Rec.Get(1);
                    ChangeVarU(Rec, Pos);
                    ChangeValU(Rec, Pos);
                    Result := 'r=' + Rec.Name + '/' + Format(Rec.Amount);
                end;
            'evaluate':
                begin
                    Rec.Get(1);
                    Evaluate(Rec.Name, 'ev' + Pos);
                    Evaluate(Rec.Amount, '12');
                    Evaluate(Rec.Qty, '3');
                    Evaluate(Rec.Id, '7');
                    Ok := Evaluate(Rec.Amount, 'bad');
                    Result := 'r=' + Format(Rec.Id) + '/' + Rec.Name + '/' + Format(Rec.Amount) + '/' + Format(Rec.Qty) + ' ok=' + Format(Ok);
                end;
            'recref':
                begin
                    RecRef2.Open(Database::"GWH U");
                    RecRef2.FindFirst();
                    RecRef2.SetTable(Rec);
                    Result := 'open=' + Rec.Name;
                    RecRef.GetTable(Rec);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 'rr' + Pos;
                    RecRef.SetTable(Rec);
                    Result += ' set=' + Rec.Name;
                end;
            'transfer':
                begin
                    O.Get(1);
                    Rec.TransferFields(O);
                    Result := 'r=' + Format(Rec.Id) + '/' + Rec.Name + '/' + Format(Rec.Amount);
                end;
            'clearinit':
                begin
                    Rec.Get(1);
                    Rec.SetRange(Id, 1);
                    Clear(Rec);
                    Result := 'clear=' + Format(Rec.Id) + '/' + Rec.Name + '/[' + Rec.GetFilters() + ']';
                    Rec.Get(1);
                    Rec.Name := 'ci' + Pos;
                    Rec.Init();
                    Result += ' init=' + Format(Rec.Id) + '/' + Rec.Name + '/' + Format(Rec.Amount);
                end;
        end;
        if DbId <> 0 then begin
            Rec.Id := DbId;
            Rec.Name := 'db';
            Rec.Insert();
            Rec.Amount += 1;
            Rec.Modify();
            Result += ' db=' + Format(Rec.Id) + '/' + Format(Rec.Amount);
        end;
        exit(Result);
    end;

    local procedure IncrAmountU(Line: Record "GWH U"; var Total: Record "GWH U")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
    end;

    local procedure ChangeVarU(var Target: Record "GWH U"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeValU(Target: Record "GWH U"; Pos: Text)
    begin
        Target.Name := 'val' + Pos;
    end;
}

page 78333 "GWH Order Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GWH D";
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
                    YesNo: Codeunit "GWH YesNo";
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

page 78334 "GWH Invoice Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GWH D";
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
                    YesNo: Codeunit "GWH YesNo";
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

page 78335 "GWH Credit Memo Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GWH D";
    SourceTableView = where("Doc Kind" = filter("Credit Memo"));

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
                    YesNo: Codeunit "GWH YesNo";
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

page 78336 "GWH Return Order Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GWH D";
    SourceTableView = where("Doc Kind" = filter("Return Order"));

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
                    YesNo: Codeunit "GWH YesNo";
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
codeunit 78337 "GWH Mode"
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

    // The rows of GWH V and GWH U the transaction sees right after the run (fresh variables).
    procedure Rows(): Text
    var
        V: Record "GWH V";
        U: Record "GWH U";
    begin
        exit(StrSubstNo('after v=%1 u=%2', V.Count(), U.Count()));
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
// logs the result, lifts GWH X with a new variable (the StopPreviewMode shape) and raises Error('END').
codeunit 78338 "GWH Preview"
{
    procedure Preview(Subscriber: Variant; RecVar: Variant)
    begin
        PreviewStart(Subscriber, RecVar);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PreviewStart(Subscriber: Variant; RecVar: Variant)
    var
        Mode: Codeunit "GWH Mode";
        RunResult: Boolean;
    begin
        RunResult := RunPreview(Subscriber, RecVar);
        Mode.RunLog('run=' + Format(RunResult));
        Mode.RunLog('text=' + GetLastErrorText());
        Mode.RunLog('code=' + GetLastErrorCode());
        Mode.RunLog(Mode.Rows());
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
        X: Record "GWH X";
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
codeunit 78339 "GWH YesNo"
{
    EventSubscriberInstance = Manual;

    procedure Preview(var D: Record "GWH D")
    var
        GWHPreview: Codeunit "GWH Preview";
        YesNo: Codeunit "GWH YesNo";
    begin
        BindSubscription(YesNo);
        GWHPreview.Preview(YesNo, D);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"GWH Preview", 'OnRunPreview', '', false, false)]
    local procedure OnRunPreview(var Result: Boolean; Subscriber: Variant; RecVar: Variant)
    var
        D: Record "GWH D";
        InnerPost: Codeunit "GWH Inner Post";
        Mode: Codeunit "GWH Mode";
        RecRef: RecordRef;
    begin
        D.Copy(RecVar);
        Result := InnerPost.Run(D);
        RecRef.GetTable(D);
        Mode.RunLog('arg ' + Mode.Describe(RecRef) + ' name=' + D.Name);
    end;
}

// The general ledger posting codeunit (the shape of codeunit 12, held by the run codeunit): its global GlobalV is the entry record,
// the only variable that calls Consistent on GWH V. GV and GU are two more globals. The write kinds run on each global directly
// (gm, gv, gu) or through a table procedure of the global's Rec (tm, tgv, tgu).
codeunit 78340 "GWH GL Post"
{
    var
        GlobalV: Record "GWH V";
        GV: Record "GWH V";
        GU: Record "GWH U";

    procedure Mark()
    begin
        GlobalV.Consistent(false);
    end;

    procedure Lift()
    begin
        GlobalV.Consistent(true);
    end;

    procedure Write(Holder: Text; Kind: Text; Pos: Text; DbId: Integer): Text
    begin
        case Holder of
            'gm':
                exit(KindGlobalV(Kind, Pos, DbId));
            'gv':
                exit(KindGV(Kind, Pos, DbId));
            'gu':
                exit(KindGU(Kind, Pos, DbId));
            'tm':
                exit(GlobalV.WriteKind(Kind, Pos, DbId));
            'tgv':
                exit(GV.WriteKind(Kind, Pos, DbId));
            'tgu':
                exit(GU.WriteKind(Kind, Pos, DbId));
        end;
    end;

    local procedure KindGlobalV(Kind: Text; Pos: Text; DbId: Integer): Text
    var
        Other: Record "GWH V";
        Saved: Record "GWH V";
        TA: Record "GWH V" temporary;
        O: Record "GWH U";
        RecRef: RecordRef;
        RecRef2: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        case Kind of
            'assign':
                begin
                    GlobalV.Get(1);
                    GlobalV.Mark(true);
                    Other := GlobalV;
                    Other.Name := 'as' + Pos;
                    Result := 'r=' + GlobalV.Name + ' o=' + Other.Name;
                    GlobalV.MarkedOnly(true);
                    Other.MarkedOnly(true);
                    Result += ' rm=' + Format(GlobalV.Count()) + ' om=' + Format(Other.Count());
                    GlobalV.MarkedOnly(false);
                    Other.MarkedOnly(false);
                    GlobalV := Other;
                    Result += ' r2=' + GlobalV.Name;
                    GlobalV.Name := 'hdr' + Pos;
                    Saved := GlobalV;
                    GlobalV.ReadIsolation := IsolationLevel::ReadCommitted;
                    GlobalV.Get(1);
                    GlobalV := Saved;
                    Result += ' gph=' + GlobalV.Name;
                end;
            'assigntemp':
                begin
                    GlobalV.Get(1);
                    TA := GlobalV;
                    TA.Insert();
                    TA.Name := 'ta' + Pos;
                    TA.Modify();
                    GlobalV := TA;
                    Result := 'r=' + GlobalV.Name + ' rt=' + Format(GlobalV.IsTemporary()) + ' ta=' + Format(TA.Count());
                end;
            'round':
                begin
                    Other.Get(1);
                    IncrAmountV(Other, GlobalV);
                    GlobalV.Qty += 2;
                    Saved := Other;
                    Other.Amount := Round(Other.Amount / 3, 0.01);
                    Result := 'line=' + Format(Other.Amount) + ' total=' + Format(GlobalV.Amount) + '/' + Format(GlobalV.Qty) + ' saved=' + Format(Saved.Amount);
                end;
            'varwriteback':
                begin
                    GlobalV.Get(1);
                    ChangeVarV(GlobalV, Pos);
                    ChangeValV(GlobalV, Pos);
                    Result := 'r=' + GlobalV.Name + '/' + Format(GlobalV.Amount);
                end;
            'evaluate':
                begin
                    GlobalV.Get(1);
                    Evaluate(GlobalV.Name, 'ev' + Pos);
                    Evaluate(GlobalV.Amount, '12');
                    Evaluate(GlobalV.Qty, '3');
                    Evaluate(GlobalV.Id, '7');
                    Ok := Evaluate(GlobalV.Amount, 'bad');
                    Result := 'r=' + Format(GlobalV.Id) + '/' + GlobalV.Name + '/' + Format(GlobalV.Amount) + '/' + Format(GlobalV.Qty) + ' ok=' + Format(Ok);
                end;
            'recref':
                begin
                    RecRef2.Open(Database::"GWH V");
                    RecRef2.FindFirst();
                    RecRef2.SetTable(GlobalV);
                    Result := 'open=' + GlobalV.Name;
                    RecRef.GetTable(GlobalV);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 'rr' + Pos;
                    RecRef.SetTable(GlobalV);
                    Result += ' set=' + GlobalV.Name;
                end;
            'transfer':
                begin
                    O.Get(1);
                    GlobalV.TransferFields(O);
                    Result := 'r=' + Format(GlobalV.Id) + '/' + GlobalV.Name + '/' + Format(GlobalV.Amount);
                end;
            'clearinit':
                begin
                    GlobalV.Get(1);
                    GlobalV.SetRange(Id, 1);
                    Clear(GlobalV);
                    Result := 'clear=' + Format(GlobalV.Id) + '/' + GlobalV.Name + '/[' + GlobalV.GetFilters() + ']';
                    GlobalV.Get(1);
                    GlobalV.Name := 'ci' + Pos;
                    GlobalV.Init();
                    Result += ' init=' + Format(GlobalV.Id) + '/' + GlobalV.Name + '/' + Format(GlobalV.Amount);
                end;
        end;
        if DbId <> 0 then begin
            GlobalV.Id := DbId;
            GlobalV.Name := 'db';
            GlobalV.Insert();
            GlobalV.Amount += 1;
            GlobalV.Modify();
            Result += ' db=' + Format(GlobalV.Id) + '/' + Format(GlobalV.Amount);
        end;
        exit(Result);
    end;

    local procedure KindGV(Kind: Text; Pos: Text; DbId: Integer): Text
    var
        Other: Record "GWH V";
        Saved: Record "GWH V";
        TA: Record "GWH V" temporary;
        O: Record "GWH U";
        RecRef: RecordRef;
        RecRef2: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        case Kind of
            'assign':
                begin
                    GV.Get(1);
                    GV.Mark(true);
                    Other := GV;
                    Other.Name := 'as' + Pos;
                    Result := 'r=' + GV.Name + ' o=' + Other.Name;
                    GV.MarkedOnly(true);
                    Other.MarkedOnly(true);
                    Result += ' rm=' + Format(GV.Count()) + ' om=' + Format(Other.Count());
                    GV.MarkedOnly(false);
                    Other.MarkedOnly(false);
                    GV := Other;
                    Result += ' r2=' + GV.Name;
                    GV.Name := 'hdr' + Pos;
                    Saved := GV;
                    GV.ReadIsolation := IsolationLevel::ReadCommitted;
                    GV.Get(1);
                    GV := Saved;
                    Result += ' gph=' + GV.Name;
                end;
            'assigntemp':
                begin
                    GV.Get(1);
                    TA := GV;
                    TA.Insert();
                    TA.Name := 'ta' + Pos;
                    TA.Modify();
                    GV := TA;
                    Result := 'r=' + GV.Name + ' rt=' + Format(GV.IsTemporary()) + ' ta=' + Format(TA.Count());
                end;
            'round':
                begin
                    Other.Get(1);
                    IncrAmountV(Other, GV);
                    GV.Qty += 2;
                    Saved := Other;
                    Other.Amount := Round(Other.Amount / 3, 0.01);
                    Result := 'line=' + Format(Other.Amount) + ' total=' + Format(GV.Amount) + '/' + Format(GV.Qty) + ' saved=' + Format(Saved.Amount);
                end;
            'varwriteback':
                begin
                    GV.Get(1);
                    ChangeVarV(GV, Pos);
                    ChangeValV(GV, Pos);
                    Result := 'r=' + GV.Name + '/' + Format(GV.Amount);
                end;
            'evaluate':
                begin
                    GV.Get(1);
                    Evaluate(GV.Name, 'ev' + Pos);
                    Evaluate(GV.Amount, '12');
                    Evaluate(GV.Qty, '3');
                    Evaluate(GV.Id, '7');
                    Ok := Evaluate(GV.Amount, 'bad');
                    Result := 'r=' + Format(GV.Id) + '/' + GV.Name + '/' + Format(GV.Amount) + '/' + Format(GV.Qty) + ' ok=' + Format(Ok);
                end;
            'recref':
                begin
                    RecRef2.Open(Database::"GWH V");
                    RecRef2.FindFirst();
                    RecRef2.SetTable(GV);
                    Result := 'open=' + GV.Name;
                    RecRef.GetTable(GV);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 'rr' + Pos;
                    RecRef.SetTable(GV);
                    Result += ' set=' + GV.Name;
                end;
            'transfer':
                begin
                    O.Get(1);
                    GV.TransferFields(O);
                    Result := 'r=' + Format(GV.Id) + '/' + GV.Name + '/' + Format(GV.Amount);
                end;
            'clearinit':
                begin
                    GV.Get(1);
                    GV.SetRange(Id, 1);
                    Clear(GV);
                    Result := 'clear=' + Format(GV.Id) + '/' + GV.Name + '/[' + GV.GetFilters() + ']';
                    GV.Get(1);
                    GV.Name := 'ci' + Pos;
                    GV.Init();
                    Result += ' init=' + Format(GV.Id) + '/' + GV.Name + '/' + Format(GV.Amount);
                end;
        end;
        if DbId <> 0 then begin
            GV.Id := DbId;
            GV.Name := 'db';
            GV.Insert();
            GV.Amount += 1;
            GV.Modify();
            Result += ' db=' + Format(GV.Id) + '/' + Format(GV.Amount);
        end;
        exit(Result);
    end;

    local procedure KindGU(Kind: Text; Pos: Text; DbId: Integer): Text
    var
        Other: Record "GWH U";
        Saved: Record "GWH U";
        TA: Record "GWH U" temporary;
        O: Record "GWH V";
        RecRef: RecordRef;
        RecRef2: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        case Kind of
            'assign':
                begin
                    GU.Get(1);
                    GU.Mark(true);
                    Other := GU;
                    Other.Name := 'as' + Pos;
                    Result := 'r=' + GU.Name + ' o=' + Other.Name;
                    GU.MarkedOnly(true);
                    Other.MarkedOnly(true);
                    Result += ' rm=' + Format(GU.Count()) + ' om=' + Format(Other.Count());
                    GU.MarkedOnly(false);
                    Other.MarkedOnly(false);
                    GU := Other;
                    Result += ' r2=' + GU.Name;
                    GU.Name := 'hdr' + Pos;
                    Saved := GU;
                    GU.ReadIsolation := IsolationLevel::ReadCommitted;
                    GU.Get(1);
                    GU := Saved;
                    Result += ' gph=' + GU.Name;
                end;
            'assigntemp':
                begin
                    GU.Get(1);
                    TA := GU;
                    TA.Insert();
                    TA.Name := 'ta' + Pos;
                    TA.Modify();
                    GU := TA;
                    Result := 'r=' + GU.Name + ' rt=' + Format(GU.IsTemporary()) + ' ta=' + Format(TA.Count());
                end;
            'round':
                begin
                    Other.Get(1);
                    IncrAmountU(Other, GU);
                    GU.Qty += 2;
                    Saved := Other;
                    Other.Amount := Round(Other.Amount / 3, 0.01);
                    Result := 'line=' + Format(Other.Amount) + ' total=' + Format(GU.Amount) + '/' + Format(GU.Qty) + ' saved=' + Format(Saved.Amount);
                end;
            'varwriteback':
                begin
                    GU.Get(1);
                    ChangeVarU(GU, Pos);
                    ChangeValU(GU, Pos);
                    Result := 'r=' + GU.Name + '/' + Format(GU.Amount);
                end;
            'evaluate':
                begin
                    GU.Get(1);
                    Evaluate(GU.Name, 'ev' + Pos);
                    Evaluate(GU.Amount, '12');
                    Evaluate(GU.Qty, '3');
                    Evaluate(GU.Id, '7');
                    Ok := Evaluate(GU.Amount, 'bad');
                    Result := 'r=' + Format(GU.Id) + '/' + GU.Name + '/' + Format(GU.Amount) + '/' + Format(GU.Qty) + ' ok=' + Format(Ok);
                end;
            'recref':
                begin
                    RecRef2.Open(Database::"GWH U");
                    RecRef2.FindFirst();
                    RecRef2.SetTable(GU);
                    Result := 'open=' + GU.Name;
                    RecRef.GetTable(GU);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 'rr' + Pos;
                    RecRef.SetTable(GU);
                    Result += ' set=' + GU.Name;
                end;
            'transfer':
                begin
                    O.Get(1);
                    GU.TransferFields(O);
                    Result := 'r=' + Format(GU.Id) + '/' + GU.Name + '/' + Format(GU.Amount);
                end;
            'clearinit':
                begin
                    GU.Get(1);
                    GU.SetRange(Id, 1);
                    Clear(GU);
                    Result := 'clear=' + Format(GU.Id) + '/' + GU.Name + '/[' + GU.GetFilters() + ']';
                    GU.Get(1);
                    GU.Name := 'ci' + Pos;
                    GU.Init();
                    Result += ' init=' + Format(GU.Id) + '/' + GU.Name + '/' + Format(GU.Amount);
                end;
        end;
        if DbId <> 0 then begin
            GU.Id := DbId;
            GU.Name := 'db';
            GU.Insert();
            GU.Amount += 1;
            GU.Modify();
            Result += ' db=' + Format(GU.Id) + '/' + Format(GU.Amount);
        end;
        exit(Result);
    end;

    local procedure IncrAmountV(Line: Record "GWH V"; var Total: Record "GWH V")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
    end;

    local procedure ChangeVarV(var Target: Record "GWH V"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeValV(Target: Record "GWH V"; Pos: Text)
    begin
        Target.Name := 'val' + Pos;
    end;

    local procedure IncrAmountU(Line: Record "GWH U"; var Total: Record "GWH U")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
    end;

    local procedure ChangeVarU(var Target: Record "GWH U"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeValU(Target: Record "GWH U"; Pos: Text)
    begin
        Target.Name := 'val' + Pos;
    end;
}

// The inventory posting codeunit (the shape of Inventory Posting To G/L): held in a global of GWH Inner Post; the write kinds run
// on its globals IV and IU directly (iv, iu).
codeunit 78341 "GWH Inv Post"
{
    var
        IV: Record "GWH V";
        IU: Record "GWH U";

    procedure Write(Holder: Text; Kind: Text; Pos: Text; DbId: Integer): Text
    begin
        case Holder of
            'iv':
                exit(KindIV(Kind, Pos, DbId));
            'iu':
                exit(KindIU(Kind, Pos, DbId));
        end;
    end;

    local procedure KindIV(Kind: Text; Pos: Text; DbId: Integer): Text
    var
        Other: Record "GWH V";
        Saved: Record "GWH V";
        TA: Record "GWH V" temporary;
        O: Record "GWH U";
        RecRef: RecordRef;
        RecRef2: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        case Kind of
            'assign':
                begin
                    IV.Get(1);
                    IV.Mark(true);
                    Other := IV;
                    Other.Name := 'as' + Pos;
                    Result := 'r=' + IV.Name + ' o=' + Other.Name;
                    IV.MarkedOnly(true);
                    Other.MarkedOnly(true);
                    Result += ' rm=' + Format(IV.Count()) + ' om=' + Format(Other.Count());
                    IV.MarkedOnly(false);
                    Other.MarkedOnly(false);
                    IV := Other;
                    Result += ' r2=' + IV.Name;
                    IV.Name := 'hdr' + Pos;
                    Saved := IV;
                    IV.ReadIsolation := IsolationLevel::ReadCommitted;
                    IV.Get(1);
                    IV := Saved;
                    Result += ' gph=' + IV.Name;
                end;
            'assigntemp':
                begin
                    IV.Get(1);
                    TA := IV;
                    TA.Insert();
                    TA.Name := 'ta' + Pos;
                    TA.Modify();
                    IV := TA;
                    Result := 'r=' + IV.Name + ' rt=' + Format(IV.IsTemporary()) + ' ta=' + Format(TA.Count());
                end;
            'round':
                begin
                    Other.Get(1);
                    IncrAmountV(Other, IV);
                    IV.Qty += 2;
                    Saved := Other;
                    Other.Amount := Round(Other.Amount / 3, 0.01);
                    Result := 'line=' + Format(Other.Amount) + ' total=' + Format(IV.Amount) + '/' + Format(IV.Qty) + ' saved=' + Format(Saved.Amount);
                end;
            'varwriteback':
                begin
                    IV.Get(1);
                    ChangeVarV(IV, Pos);
                    ChangeValV(IV, Pos);
                    Result := 'r=' + IV.Name + '/' + Format(IV.Amount);
                end;
            'evaluate':
                begin
                    IV.Get(1);
                    Evaluate(IV.Name, 'ev' + Pos);
                    Evaluate(IV.Amount, '12');
                    Evaluate(IV.Qty, '3');
                    Evaluate(IV.Id, '7');
                    Ok := Evaluate(IV.Amount, 'bad');
                    Result := 'r=' + Format(IV.Id) + '/' + IV.Name + '/' + Format(IV.Amount) + '/' + Format(IV.Qty) + ' ok=' + Format(Ok);
                end;
            'recref':
                begin
                    RecRef2.Open(Database::"GWH V");
                    RecRef2.FindFirst();
                    RecRef2.SetTable(IV);
                    Result := 'open=' + IV.Name;
                    RecRef.GetTable(IV);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 'rr' + Pos;
                    RecRef.SetTable(IV);
                    Result += ' set=' + IV.Name;
                end;
            'transfer':
                begin
                    O.Get(1);
                    IV.TransferFields(O);
                    Result := 'r=' + Format(IV.Id) + '/' + IV.Name + '/' + Format(IV.Amount);
                end;
            'clearinit':
                begin
                    IV.Get(1);
                    IV.SetRange(Id, 1);
                    Clear(IV);
                    Result := 'clear=' + Format(IV.Id) + '/' + IV.Name + '/[' + IV.GetFilters() + ']';
                    IV.Get(1);
                    IV.Name := 'ci' + Pos;
                    IV.Init();
                    Result += ' init=' + Format(IV.Id) + '/' + IV.Name + '/' + Format(IV.Amount);
                end;
        end;
        if DbId <> 0 then begin
            IV.Id := DbId;
            IV.Name := 'db';
            IV.Insert();
            IV.Amount += 1;
            IV.Modify();
            Result += ' db=' + Format(IV.Id) + '/' + Format(IV.Amount);
        end;
        exit(Result);
    end;

    local procedure KindIU(Kind: Text; Pos: Text; DbId: Integer): Text
    var
        Other: Record "GWH U";
        Saved: Record "GWH U";
        TA: Record "GWH U" temporary;
        O: Record "GWH V";
        RecRef: RecordRef;
        RecRef2: RecordRef;
        FldRef: FieldRef;
        Ok: Boolean;
        Result: Text;
    begin
        case Kind of
            'assign':
                begin
                    IU.Get(1);
                    IU.Mark(true);
                    Other := IU;
                    Other.Name := 'as' + Pos;
                    Result := 'r=' + IU.Name + ' o=' + Other.Name;
                    IU.MarkedOnly(true);
                    Other.MarkedOnly(true);
                    Result += ' rm=' + Format(IU.Count()) + ' om=' + Format(Other.Count());
                    IU.MarkedOnly(false);
                    Other.MarkedOnly(false);
                    IU := Other;
                    Result += ' r2=' + IU.Name;
                    IU.Name := 'hdr' + Pos;
                    Saved := IU;
                    IU.ReadIsolation := IsolationLevel::ReadCommitted;
                    IU.Get(1);
                    IU := Saved;
                    Result += ' gph=' + IU.Name;
                end;
            'assigntemp':
                begin
                    IU.Get(1);
                    TA := IU;
                    TA.Insert();
                    TA.Name := 'ta' + Pos;
                    TA.Modify();
                    IU := TA;
                    Result := 'r=' + IU.Name + ' rt=' + Format(IU.IsTemporary()) + ' ta=' + Format(TA.Count());
                end;
            'round':
                begin
                    Other.Get(1);
                    IncrAmountU(Other, IU);
                    IU.Qty += 2;
                    Saved := Other;
                    Other.Amount := Round(Other.Amount / 3, 0.01);
                    Result := 'line=' + Format(Other.Amount) + ' total=' + Format(IU.Amount) + '/' + Format(IU.Qty) + ' saved=' + Format(Saved.Amount);
                end;
            'varwriteback':
                begin
                    IU.Get(1);
                    ChangeVarU(IU, Pos);
                    ChangeValU(IU, Pos);
                    Result := 'r=' + IU.Name + '/' + Format(IU.Amount);
                end;
            'evaluate':
                begin
                    IU.Get(1);
                    Evaluate(IU.Name, 'ev' + Pos);
                    Evaluate(IU.Amount, '12');
                    Evaluate(IU.Qty, '3');
                    Evaluate(IU.Id, '7');
                    Ok := Evaluate(IU.Amount, 'bad');
                    Result := 'r=' + Format(IU.Id) + '/' + IU.Name + '/' + Format(IU.Amount) + '/' + Format(IU.Qty) + ' ok=' + Format(Ok);
                end;
            'recref':
                begin
                    RecRef2.Open(Database::"GWH U");
                    RecRef2.FindFirst();
                    RecRef2.SetTable(IU);
                    Result := 'open=' + IU.Name;
                    RecRef.GetTable(IU);
                    FldRef := RecRef.Field(2);
                    FldRef.Value := 'rr' + Pos;
                    RecRef.SetTable(IU);
                    Result += ' set=' + IU.Name;
                end;
            'transfer':
                begin
                    O.Get(1);
                    IU.TransferFields(O);
                    Result := 'r=' + Format(IU.Id) + '/' + IU.Name + '/' + Format(IU.Amount);
                end;
            'clearinit':
                begin
                    IU.Get(1);
                    IU.SetRange(Id, 1);
                    Clear(IU);
                    Result := 'clear=' + Format(IU.Id) + '/' + IU.Name + '/[' + IU.GetFilters() + ']';
                    IU.Get(1);
                    IU.Name := 'ci' + Pos;
                    IU.Init();
                    Result += ' init=' + Format(IU.Id) + '/' + IU.Name + '/' + Format(IU.Amount);
                end;
        end;
        if DbId <> 0 then begin
            IU.Id := DbId;
            IU.Name := 'db';
            IU.Insert();
            IU.Amount += 1;
            IU.Modify();
            Result += ' db=' + Format(IU.Id) + '/' + Format(IU.Amount);
        end;
        exit(Result);
    end;

    local procedure IncrAmountV(Line: Record "GWH V"; var Total: Record "GWH V")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
    end;

    local procedure ChangeVarV(var Target: Record "GWH V"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeValV(Target: Record "GWH V"; Pos: Text)
    begin
        Target.Name := 'val' + Pos;
    end;

    local procedure IncrAmountU(Line: Record "GWH U"; var Total: Record "GWH U")
    begin
        Total.Amount += Line.Amount;
        Line.Amount := 0;
    end;

    local procedure ChangeVarU(var Target: Record "GWH U"; Pos: Text)
    begin
        Target.Name := 'wb' + Pos;
        Target.Amount += 1;
    end;

    local procedure ChangeValU(Target: Record "GWH U"; Pos: Text)
    begin
        Target.Name := 'val' + Pos;
    end;
}

// The inner posting codeunit (the shape of codeunit 90): its globals are the GWH GL Post instance that marks and the GWH Inv Post
// instance. It logs the filter state of its argument, then runs the steps. w-<kind>-<holder>-<pos> runs a write kind; x-... runs
// it and then Insert and Modify on the same variable (key 1000 + 100 * holder + 10 * kind + position).
codeunit 78342 "GWH Inner Post"
{
    TableNo = "GWH D";

    var
        GLPost: Codeunit "GWH GL Post";
        InvPost: Codeunit "GWH Inv Post";

    trigger OnRun()
    var
        Mode: Codeunit "GWH Mode";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        Mode.RunLog('inner ' + Mode.Describe(RecRef) + ' name=' + Rec.Name);
        RunSteps();
    end;

    local procedure RunSteps()
    var
        Mode: Codeunit "GWH Mode";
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
                    Parts := Step.Split('-');
                    if Parts.Get(1) = 'all' then
                        WriteAll(Parts.Get(2) = 'x', Parts.Get(3))
                    else
                        WriteLogged(Parts.Get(1) = 'x', Parts.Get(2), Parts.Get(3), Parts.Get(4));
                end;
            end;
    end;

    // all-<w|x>-<pos>: every kind on every holder.
    local procedure WriteAll(Db: Boolean; Pos: Text)
    var
        Holders: List of [Text];
        Kinds: List of [Text];
        Kind: Text;
        Holder: Text;
    begin
        Holders.AddRange('tlv', 'tlu', 'tgv', 'tgu', 'tm', 'gm', 'gv', 'gu', 'iv', 'iu');
        Kinds.AddRange('assign', 'assigntemp', 'round', 'varwriteback', 'evaluate', 'recref', 'transfer', 'clearinit');
        foreach Kind in Kinds do
            foreach Holder in Holders do
                WriteLogged(Db, Kind, Holder, Pos);
    end;

    local procedure WriteLogged(Db: Boolean; Kind: Text; Holder: Text; Pos: Text)
    var
        Mode: Codeunit "GWH Mode";
    begin
        Mode.WriteLog(Kind + '-' + Holder + '-' + Pos + ':' + WriteStep(Db, Kind, Holder, Pos));
    end;

    local procedure WriteStep(Db: Boolean; Kind: Text; Holder: Text; Pos: Text): Text
    var
        LV: Record "GWH V";
        LU: Record "GWH U";
        Holders: List of [Text];
        Kinds: List of [Text];
        DbId: Integer;
    begin
        Holders.AddRange('tlv', 'tlu', 'tgv', 'tgu', 'tm', 'gm', 'gv', 'gu', 'iv', 'iu');
        Kinds.AddRange('assign', 'assigntemp', 'round', 'varwriteback', 'evaluate', 'recref', 'transfer', 'clearinit');
        if Db then
            DbId := 1000 + 100 * Holders.IndexOf(Holder) + 10 * Kinds.IndexOf(Kind) + StrPos('pba', Pos);
        case Holder of
            'tlv':
                exit(LV.WriteKind(Kind, Pos, DbId));
            'tlu':
                exit(LU.WriteKind(Kind, Pos, DbId));
            'iv', 'iu':
                exit(InvPost.Write(Holder, Kind, Pos, DbId));
            else
                exit(GLPost.Write(Holder, Kind, Pos, DbId));
        end;
    end;

    // The preview state shape: insert a row and mark the table from a local variable that is gone when the procedure returns.
    local procedure StartX()
    var
        X: Record "GWH X";
    begin
        X.Init();
        X.Id := 50;
        X.Name := 'state';
        X.Insert();
        X.Consistent(false);
    end;
}

codeunit 78343 "GWH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "GWH Mode";

    // Every cell starts with committed rows: GWH D (Order, 1) o1, (Invoice, 1) i1, (Invoice, 2) i2, (Credit Memo, 1) c1,
    // (Return Order, 1) r1; GWH V 1 v1 Amount 10; GWH U 1 u1 Amount 20; GWH X empty.
    local procedure Initialize(Steps: Text)
    var
        X: Record "GWH X";
        V: Record "GWH V";
        U: Record "GWH U";
        D: Record "GWH D";
    begin
        X.Consistent(true);
        V.Consistent(true);
        X.DeleteAll();
        V.DeleteAll();
        U.DeleteAll();
        D.DeleteAll();
        InsertD(D."Doc Kind"::Order, '1', 'o1');
        InsertD(D."Doc Kind"::Invoice, '1', 'i1');
        InsertD(D."Doc Kind"::Invoice, '2', 'i2');
        InsertD(D."Doc Kind"::"Credit Memo", '1', 'c1');
        InsertD(D."Doc Kind"::"Return Order", '1', 'r1');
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

    local procedure InsertD(DocKind: Enum "GWH Kind"; No: Code[20]; NewName: Text[30])
    var
        D: Record "GWH D";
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
        X: Record "GWH X";
        V: Record "GWH V";
        U: Record "GWH U";
        D: Record "GWH D";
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

    // Opens the card of the page and invokes Preview (path Preview: Page.Run under Trap) or Post (path Post: OpenEdit, GoToRecord).
    local procedure DocThenEnd(Path: Text; PageName: Text)
    var
        D: Record "GWH D";
    begin
        case PageName of
            'Order':
                begin
                    D.Get(D."Doc Kind"::Order, '1');
                    DocOrder(Path, D);
                end;
            'Invoice':
                begin
                    D.Get(D."Doc Kind"::Invoice, '1');
                    DocInvoice(Path, D);
                end;
            'CreditMemo':
                begin
                    D.Get(D."Doc Kind"::"Credit Memo", '1');
                    DocCreditMemo(Path, D);
                end;
            'ReturnOrder':
                begin
                    D.Get(D."Doc Kind"::"Return Order", '1');
                    DocReturnOrder(Path, D);
                end;
        end;
        Error('NOT REACHED');
    end;

    local procedure DocOrder(Path: Text; D: Record "GWH D")
    var
        Card: TestPage "GWH Order Card";
    begin
        case Path of
            'Preview':
                begin
                    Card.Trap();
                    Page.Run(Page::"GWH Order Card", D);
                    Card.Preview.Invoke();
                end;
            'Post':
                begin
                    Card.OpenEdit();
                    Card.GoToRecord(D);
                    Card.Post.Invoke();
                end;
        end;
    end;

    local procedure DocInvoice(Path: Text; D: Record "GWH D")
    var
        Card: TestPage "GWH Invoice Card";
    begin
        case Path of
            'Preview':
                begin
                    Card.Trap();
                    Page.Run(Page::"GWH Invoice Card", D);
                    Card.Preview.Invoke();
                end;
            'Post':
                begin
                    Card.OpenEdit();
                    Card.GoToRecord(D);
                    Card.Post.Invoke();
                end;
        end;
    end;

    local procedure DocCreditMemo(Path: Text; D: Record "GWH D")
    var
        Card: TestPage "GWH Credit Memo Card";
    begin
        case Path of
            'Preview':
                begin
                    Card.Trap();
                    Page.Run(Page::"GWH Credit Memo Card", D);
                    Card.Preview.Invoke();
                end;
            'Post':
                begin
                    Card.OpenEdit();
                    Card.GoToRecord(D);
                    Card.Post.Invoke();
                end;
        end;
    end;

    local procedure DocReturnOrder(Path: Text; D: Record "GWH D")
    var
        Card: TestPage "GWH Return Order Card";
    begin
        case Path of
            'Preview':
                begin
                    Card.Trap();
                    Page.Run(Page::"GWH Return Order Card", D);
                    Card.Preview.Invoke();
                end;
            'Post':
                begin
                    Card.OpenEdit();
                    Card.GoToRecord(D);
                    Card.Post.Invoke();
                end;
        end;
    end;

    // One cell: the run under asserterror, its logs (the write log only when WithWrites), a later Commit, the durable rows.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; Path: Text; PageName: Text; Steps: Text; WithWrites: Boolean)
    begin
        Initialize(Steps);
        asserterror DocThenEnd(Path, PageName);
        Observer.ObserveError('run end');
        Observer.Observe('run log', Mode.GetRunLog());
        if WithWrites then
            Observer.Observe('write log', Mode.GetWriteLog());
        // What the caller's transaction holds after the asserterror rolled back its uncommitted writes.
        Observer.Observe('caller rows', Mode.Rows());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
    end;

    [Test]
    procedure WH_Preview_TableRecLocalV_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tlv-p,w-assigntemp-tlv-p,w-round-tlv-p,w-varwriteback-tlv-p,w-evaluate-tlv-p,w-recref-tlv-p,w-transfer-tlv-p,w-clearinit-tlv-p,mf,w-assign-tlv-b,w-assigntemp-tlv-b,w-round-tlv-b,w-varwriteback-tlv-b,w-evaluate-tlv-b,w-recref-tlv-b,w-transfer-tlv-b,w-clearinit-tlv-b,mf,w-assign-tlv-a,w-assigntemp-tlv-a,w-round-tlv-a,w-varwriteback-tlv-a,w-evaluate-tlv-a,w-recref-tlv-a,w-transfer-tlv-a,w-clearinit-tlv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlv-p:r=tap rt=No ta=1;round-tlv-p:line=3.33 total=10/2 saved=10;varwriteback-tlv-p:r=wbp/11;evaluate-tlv-p:r=7/evp/12/3 ok=No;recref-tlv-p:open=v1 set=rrp;transfer-tlv-p:r=1/u1/20;clearinit-tlv-p:clear=0//[] init=1//0;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlv-b:r=tab rt=No ta=1;round-tlv-b:line=3.33 total=10/2 saved=10;varwriteback-tlv-b:r=wbb/11;evaluate-tlv-b:r=7/evb/12/3 ok=No;recref-tlv-b:open=v1 set=rrb;transfer-tlv-b:r=1/u1/20;clearinit-tlv-b:clear=0//[] init=1//0;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlv-a:r=taa rt=No ta=1;round-tlv-a:line=3.33 total=10/2 saved=10;varwriteback-tlv-a:r=wba/11;evaluate-tlv-a:r=7/eva/12/3 ok=No;recref-tlv-a:open=v1 set=rra;transfer-tlv-a:r=1/u1/20;clearinit-tlv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalV_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tlv-p,w-assigntemp-tlv-p,w-round-tlv-p,w-varwriteback-tlv-p,w-evaluate-tlv-p,w-recref-tlv-p,w-transfer-tlv-p,w-clearinit-tlv-p,mf,w-assign-tlv-b,w-assigntemp-tlv-b,w-round-tlv-b,w-varwriteback-tlv-b,w-evaluate-tlv-b,w-recref-tlv-b,w-transfer-tlv-b,w-clearinit-tlv-b,ml,w-assign-tlv-a,w-assigntemp-tlv-a,w-round-tlv-a,w-varwriteback-tlv-a,w-evaluate-tlv-a,w-recref-tlv-a,w-transfer-tlv-a,w-clearinit-tlv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlv-p:r=tap rt=No ta=1;round-tlv-p:line=3.33 total=10/2 saved=10;varwriteback-tlv-p:r=wbp/11;evaluate-tlv-p:r=7/evp/12/3 ok=No;recref-tlv-p:open=v1 set=rrp;transfer-tlv-p:r=1/u1/20;clearinit-tlv-p:clear=0//[] init=1//0;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlv-b:r=tab rt=No ta=1;round-tlv-b:line=3.33 total=10/2 saved=10;varwriteback-tlv-b:r=wbb/11;evaluate-tlv-b:r=7/evb/12/3 ok=No;recref-tlv-b:open=v1 set=rrb;transfer-tlv-b:r=1/u1/20;clearinit-tlv-b:clear=0//[] init=1//0;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlv-a:r=taa rt=No ta=1;round-tlv-a:line=3.33 total=10/2 saved=10;varwriteback-tlv-a:r=wba/11;evaluate-tlv-a:r=7/eva/12/3 ok=No;recref-tlv-a:open=v1 set=rra;transfer-tlv-a:r=1/u1/20;clearinit-tlv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalV_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tlv-p,w-assigntemp-tlv-p,w-round-tlv-p,w-varwriteback-tlv-p,w-evaluate-tlv-p,w-recref-tlv-p,w-transfer-tlv-p,w-clearinit-tlv-p,mf,w-assign-tlv-b,w-assigntemp-tlv-b,w-round-tlv-b,w-varwriteback-tlv-b,w-evaluate-tlv-b,w-recref-tlv-b,w-transfer-tlv-b,w-clearinit-tlv-b,mf,w-assign-tlv-a,w-assigntemp-tlv-a,w-round-tlv-a,w-varwriteback-tlv-a,w-evaluate-tlv-a,w-recref-tlv-a,w-transfer-tlv-a,w-clearinit-tlv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlv-p:r=tap rt=No ta=1;round-tlv-p:line=3.33 total=10/2 saved=10;varwriteback-tlv-p:r=wbp/11;evaluate-tlv-p:r=7/evp/12/3 ok=No;recref-tlv-p:open=v1 set=rrp;transfer-tlv-p:r=1/u1/20;clearinit-tlv-p:clear=0//[] init=1//0;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlv-b:r=tab rt=No ta=1;round-tlv-b:line=3.33 total=10/2 saved=10;varwriteback-tlv-b:r=wbb/11;evaluate-tlv-b:r=7/evb/12/3 ok=No;recref-tlv-b:open=v1 set=rrb;transfer-tlv-b:r=1/u1/20;clearinit-tlv-b:clear=0//[] init=1//0;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlv-a:r=taa rt=No ta=1;round-tlv-a:line=3.33 total=10/2 saved=10;varwriteback-tlv-a:r=wba/11;evaluate-tlv-a:r=7/eva/12/3 ok=No;recref-tlv-a:open=v1 set=rra;transfer-tlv-a:r=1/u1/20;clearinit-tlv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalV_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tlv-p,w-assigntemp-tlv-p,w-round-tlv-p,w-varwriteback-tlv-p,w-evaluate-tlv-p,w-recref-tlv-p,w-transfer-tlv-p,w-clearinit-tlv-p,mf,w-assign-tlv-b,w-assigntemp-tlv-b,w-round-tlv-b,w-varwriteback-tlv-b,w-evaluate-tlv-b,w-recref-tlv-b,w-transfer-tlv-b,w-clearinit-tlv-b,ml,w-assign-tlv-a,w-assigntemp-tlv-a,w-round-tlv-a,w-varwriteback-tlv-a,w-evaluate-tlv-a,w-recref-tlv-a,w-transfer-tlv-a,w-clearinit-tlv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlv-p:r=tap rt=No ta=1;round-tlv-p:line=3.33 total=10/2 saved=10;varwriteback-tlv-p:r=wbp/11;evaluate-tlv-p:r=7/evp/12/3 ok=No;recref-tlv-p:open=v1 set=rrp;transfer-tlv-p:r=1/u1/20;clearinit-tlv-p:clear=0//[] init=1//0;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlv-b:r=tab rt=No ta=1;round-tlv-b:line=3.33 total=10/2 saved=10;varwriteback-tlv-b:r=wbb/11;evaluate-tlv-b:r=7/evb/12/3 ok=No;recref-tlv-b:open=v1 set=rrb;transfer-tlv-b:r=1/u1/20;clearinit-tlv-b:clear=0//[] init=1//0;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlv-a:r=taa rt=No ta=1;round-tlv-a:line=3.33 total=10/2 saved=10;varwriteback-tlv-a:r=wba/11;evaluate-tlv-a:r=7/eva/12/3 ok=No;recref-tlv-a:open=v1 set=rra;transfer-tlv-a:r=1/u1/20;clearinit-tlv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalV_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tlv-p,x-assigntemp-tlv-p,x-round-tlv-p,x-varwriteback-tlv-p,x-evaluate-tlv-p,x-recref-tlv-p,x-transfer-tlv-p,x-clearinit-tlv-p,mf,x-assign-tlv-b,x-assigntemp-tlv-b,x-round-tlv-b,x-varwriteback-tlv-b,x-evaluate-tlv-b,x-recref-tlv-b,x-transfer-tlv-b,x-clearinit-tlv-b,mf,x-assign-tlv-a,x-assigntemp-tlv-a,x-round-tlv-a,x-varwriteback-tlv-a,x-evaluate-tlv-a,x-recref-tlv-a,x-transfer-tlv-a,x-clearinit-tlv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1111/11;assigntemp-tlv-p:r=tap rt=No ta=1 db=1121/11;round-tlv-p:line=3.33 total=10/2 saved=10 db=1131/11;varwriteback-tlv-p:r=wbp/11 db=1141/12;evaluate-tlv-p:r=7/evp/12/3 ok=No db=1151/13;recref-tlv-p:open=v1 set=rrp db=1161/11;transfer-tlv-p:r=1/u1/20 db=1171/21;clearinit-tlv-p:clear=0//[] init=1//0 db=1181/1;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1112/11;assigntemp-tlv-b:r=tab rt=No ta=1 db=1122/11;round-tlv-b:line=3.33 total=10/2 saved=10 db=1132/11;varwriteback-tlv-b:r=wbb/11 db=1142/12;evaluate-tlv-b:r=7/evb/12/3 ok=No db=1152/13;recref-tlv-b:open=v1 set=rrb db=1162/11;transfer-tlv-b:r=1/u1/20 db=1172/21;clearinit-tlv-b:clear=0//[] init=1//0 db=1182/1;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1113/11;assigntemp-tlv-a:r=taa rt=No ta=1 db=1123/11;round-tlv-a:line=3.33 total=10/2 saved=10 db=1133/11;varwriteback-tlv-a:r=wba/11 db=1143/12;evaluate-tlv-a:r=7/eva/12/3 ok=No db=1153/13;recref-tlv-a:open=v1 set=rra db=1163/11;transfer-tlv-a:r=1/u1/20 db=1173/21;clearinit-tlv-a:clear=0//[] init=1//0 db=1183/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalV_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tlv-p,x-assigntemp-tlv-p,x-round-tlv-p,x-varwriteback-tlv-p,x-evaluate-tlv-p,x-recref-tlv-p,x-transfer-tlv-p,x-clearinit-tlv-p,mf,x-assign-tlv-b,x-assigntemp-tlv-b,x-round-tlv-b,x-varwriteback-tlv-b,x-evaluate-tlv-b,x-recref-tlv-b,x-transfer-tlv-b,x-clearinit-tlv-b,ml,x-assign-tlv-a,x-assigntemp-tlv-a,x-round-tlv-a,x-varwriteback-tlv-a,x-evaluate-tlv-a,x-recref-tlv-a,x-transfer-tlv-a,x-clearinit-tlv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1111/11;assigntemp-tlv-p:r=tap rt=No ta=1 db=1121/11;round-tlv-p:line=3.33 total=10/2 saved=10 db=1131/11;varwriteback-tlv-p:r=wbp/11 db=1141/12;evaluate-tlv-p:r=7/evp/12/3 ok=No db=1151/13;recref-tlv-p:open=v1 set=rrp db=1161/11;transfer-tlv-p:r=1/u1/20 db=1171/21;clearinit-tlv-p:clear=0//[] init=1//0 db=1181/1;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1112/11;assigntemp-tlv-b:r=tab rt=No ta=1 db=1122/11;round-tlv-b:line=3.33 total=10/2 saved=10 db=1132/11;varwriteback-tlv-b:r=wbb/11 db=1142/12;evaluate-tlv-b:r=7/evb/12/3 ok=No db=1152/13;recref-tlv-b:open=v1 set=rrb db=1162/11;transfer-tlv-b:r=1/u1/20 db=1172/21;clearinit-tlv-b:clear=0//[] init=1//0 db=1182/1;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1113/11;assigntemp-tlv-a:r=taa rt=No ta=1 db=1123/11;round-tlv-a:line=3.33 total=10/2 saved=10 db=1133/11;varwriteback-tlv-a:r=wba/11 db=1143/12;evaluate-tlv-a:r=7/eva/12/3 ok=No db=1153/13;recref-tlv-a:open=v1 set=rra db=1163/11;transfer-tlv-a:r=1/u1/20 db=1173/21;clearinit-tlv-a:clear=0//[] init=1//0 db=1183/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalV_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tlv-p,x-assigntemp-tlv-p,x-round-tlv-p,x-varwriteback-tlv-p,x-evaluate-tlv-p,x-recref-tlv-p,x-transfer-tlv-p,x-clearinit-tlv-p,mf,x-assign-tlv-b,x-assigntemp-tlv-b,x-round-tlv-b,x-varwriteback-tlv-b,x-evaluate-tlv-b,x-recref-tlv-b,x-transfer-tlv-b,x-clearinit-tlv-b,mf,x-assign-tlv-a,x-assigntemp-tlv-a,x-round-tlv-a,x-varwriteback-tlv-a,x-evaluate-tlv-a,x-recref-tlv-a,x-transfer-tlv-a,x-clearinit-tlv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1111/11;assigntemp-tlv-p:r=tap rt=No ta=1 db=1121/11;round-tlv-p:line=3.33 total=10/2 saved=10 db=1131/11;varwriteback-tlv-p:r=wbp/11 db=1141/12;evaluate-tlv-p:r=7/evp/12/3 ok=No db=1151/13;recref-tlv-p:open=v1 set=rrp db=1161/11;transfer-tlv-p:r=1/u1/20 db=1171/21;clearinit-tlv-p:clear=0//[] init=1//0 db=1181/1;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1112/11;assigntemp-tlv-b:r=tab rt=No ta=1 db=1122/11;round-tlv-b:line=3.33 total=10/2 saved=10 db=1132/11;varwriteback-tlv-b:r=wbb/11 db=1142/12;evaluate-tlv-b:r=7/evb/12/3 ok=No db=1152/13;recref-tlv-b:open=v1 set=rrb db=1162/11;transfer-tlv-b:r=1/u1/20 db=1172/21;clearinit-tlv-b:clear=0//[] init=1//0 db=1182/1;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1113/11;assigntemp-tlv-a:r=taa rt=No ta=1 db=1123/11;round-tlv-a:line=3.33 total=10/2 saved=10 db=1133/11;varwriteback-tlv-a:r=wba/11 db=1143/12;evaluate-tlv-a:r=7/eva/12/3 ok=No db=1153/13;recref-tlv-a:open=v1 set=rra db=1163/11;transfer-tlv-a:r=1/u1/20 db=1173/21;clearinit-tlv-a:clear=0//[] init=1//0 db=1183/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalV_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tlv-p,x-assigntemp-tlv-p,x-round-tlv-p,x-varwriteback-tlv-p,x-evaluate-tlv-p,x-recref-tlv-p,x-transfer-tlv-p,x-clearinit-tlv-p,mf,x-assign-tlv-b,x-assigntemp-tlv-b,x-round-tlv-b,x-varwriteback-tlv-b,x-evaluate-tlv-b,x-recref-tlv-b,x-transfer-tlv-b,x-clearinit-tlv-b,ml,x-assign-tlv-a,x-assigntemp-tlv-a,x-round-tlv-a,x-varwriteback-tlv-a,x-evaluate-tlv-a,x-recref-tlv-a,x-transfer-tlv-a,x-clearinit-tlv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=25 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1111/11;assigntemp-tlv-p:r=tap rt=No ta=1 db=1121/11;round-tlv-p:line=3.33 total=10/2 saved=10 db=1131/11;varwriteback-tlv-p:r=wbp/11 db=1141/12;evaluate-tlv-p:r=7/evp/12/3 ok=No db=1151/13;recref-tlv-p:open=v1 set=rrp db=1161/11;transfer-tlv-p:r=1/u1/20 db=1171/21;clearinit-tlv-p:clear=0//[] init=1//0 db=1181/1;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1112/11;assigntemp-tlv-b:r=tab rt=No ta=1 db=1122/11;round-tlv-b:line=3.33 total=10/2 saved=10 db=1132/11;varwriteback-tlv-b:r=wbb/11 db=1142/12;evaluate-tlv-b:r=7/evb/12/3 ok=No db=1152/13;recref-tlv-b:open=v1 set=rrb db=1162/11;transfer-tlv-b:r=1/u1/20 db=1172/21;clearinit-tlv-b:clear=0//[] init=1//0 db=1182/1;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1113/11;assigntemp-tlv-a:r=taa rt=No ta=1 db=1123/11;round-tlv-a:line=3.33 total=10/2 saved=10 db=1133/11;varwriteback-tlv-a:r=wba/11 db=1143/12;evaluate-tlv-a:r=7/eva/12/3 ok=No db=1153/13;recref-tlv-a:open=v1 set=rra db=1163/11;transfer-tlv-a:r=1/u1/20 db=1173/21;clearinit-tlv-a:clear=0//[] init=1//0 db=1183/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalU_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tlu-p,w-assigntemp-tlu-p,w-round-tlu-p,w-varwriteback-tlu-p,w-evaluate-tlu-p,w-recref-tlu-p,w-transfer-tlu-p,w-clearinit-tlu-p,mf,w-assign-tlu-b,w-assigntemp-tlu-b,w-round-tlu-b,w-varwriteback-tlu-b,w-evaluate-tlu-b,w-recref-tlu-b,w-transfer-tlu-b,w-clearinit-tlu-b,mf,w-assign-tlu-a,w-assigntemp-tlu-a,w-round-tlu-a,w-varwriteback-tlu-a,w-evaluate-tlu-a,w-recref-tlu-a,w-transfer-tlu-a,w-clearinit-tlu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlu-p:r=tap rt=No ta=1;round-tlu-p:line=6.67 total=20/2 saved=20;varwriteback-tlu-p:r=wbp/21;evaluate-tlu-p:r=7/evp/12/3 ok=No;recref-tlu-p:open=u1 set=rrp;transfer-tlu-p:r=1/v1/10;clearinit-tlu-p:clear=0//[] init=1//0;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlu-b:r=tab rt=No ta=1;round-tlu-b:line=6.67 total=20/2 saved=20;varwriteback-tlu-b:r=wbb/21;evaluate-tlu-b:r=7/evb/12/3 ok=No;recref-tlu-b:open=u1 set=rrb;transfer-tlu-b:r=1/v1/10;clearinit-tlu-b:clear=0//[] init=1//0;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlu-a:r=taa rt=No ta=1;round-tlu-a:line=6.67 total=20/2 saved=20;varwriteback-tlu-a:r=wba/21;evaluate-tlu-a:r=7/eva/12/3 ok=No;recref-tlu-a:open=u1 set=rra;transfer-tlu-a:r=1/v1/10;clearinit-tlu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalU_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tlu-p,w-assigntemp-tlu-p,w-round-tlu-p,w-varwriteback-tlu-p,w-evaluate-tlu-p,w-recref-tlu-p,w-transfer-tlu-p,w-clearinit-tlu-p,mf,w-assign-tlu-b,w-assigntemp-tlu-b,w-round-tlu-b,w-varwriteback-tlu-b,w-evaluate-tlu-b,w-recref-tlu-b,w-transfer-tlu-b,w-clearinit-tlu-b,ml,w-assign-tlu-a,w-assigntemp-tlu-a,w-round-tlu-a,w-varwriteback-tlu-a,w-evaluate-tlu-a,w-recref-tlu-a,w-transfer-tlu-a,w-clearinit-tlu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlu-p:r=tap rt=No ta=1;round-tlu-p:line=6.67 total=20/2 saved=20;varwriteback-tlu-p:r=wbp/21;evaluate-tlu-p:r=7/evp/12/3 ok=No;recref-tlu-p:open=u1 set=rrp;transfer-tlu-p:r=1/v1/10;clearinit-tlu-p:clear=0//[] init=1//0;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlu-b:r=tab rt=No ta=1;round-tlu-b:line=6.67 total=20/2 saved=20;varwriteback-tlu-b:r=wbb/21;evaluate-tlu-b:r=7/evb/12/3 ok=No;recref-tlu-b:open=u1 set=rrb;transfer-tlu-b:r=1/v1/10;clearinit-tlu-b:clear=0//[] init=1//0;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlu-a:r=taa rt=No ta=1;round-tlu-a:line=6.67 total=20/2 saved=20;varwriteback-tlu-a:r=wba/21;evaluate-tlu-a:r=7/eva/12/3 ok=No;recref-tlu-a:open=u1 set=rra;transfer-tlu-a:r=1/v1/10;clearinit-tlu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalU_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tlu-p,w-assigntemp-tlu-p,w-round-tlu-p,w-varwriteback-tlu-p,w-evaluate-tlu-p,w-recref-tlu-p,w-transfer-tlu-p,w-clearinit-tlu-p,mf,w-assign-tlu-b,w-assigntemp-tlu-b,w-round-tlu-b,w-varwriteback-tlu-b,w-evaluate-tlu-b,w-recref-tlu-b,w-transfer-tlu-b,w-clearinit-tlu-b,mf,w-assign-tlu-a,w-assigntemp-tlu-a,w-round-tlu-a,w-varwriteback-tlu-a,w-evaluate-tlu-a,w-recref-tlu-a,w-transfer-tlu-a,w-clearinit-tlu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlu-p:r=tap rt=No ta=1;round-tlu-p:line=6.67 total=20/2 saved=20;varwriteback-tlu-p:r=wbp/21;evaluate-tlu-p:r=7/evp/12/3 ok=No;recref-tlu-p:open=u1 set=rrp;transfer-tlu-p:r=1/v1/10;clearinit-tlu-p:clear=0//[] init=1//0;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlu-b:r=tab rt=No ta=1;round-tlu-b:line=6.67 total=20/2 saved=20;varwriteback-tlu-b:r=wbb/21;evaluate-tlu-b:r=7/evb/12/3 ok=No;recref-tlu-b:open=u1 set=rrb;transfer-tlu-b:r=1/v1/10;clearinit-tlu-b:clear=0//[] init=1//0;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlu-a:r=taa rt=No ta=1;round-tlu-a:line=6.67 total=20/2 saved=20;varwriteback-tlu-a:r=wba/21;evaluate-tlu-a:r=7/eva/12/3 ok=No;recref-tlu-a:open=u1 set=rra;transfer-tlu-a:r=1/v1/10;clearinit-tlu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalU_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tlu-p,w-assigntemp-tlu-p,w-round-tlu-p,w-varwriteback-tlu-p,w-evaluate-tlu-p,w-recref-tlu-p,w-transfer-tlu-p,w-clearinit-tlu-p,mf,w-assign-tlu-b,w-assigntemp-tlu-b,w-round-tlu-b,w-varwriteback-tlu-b,w-evaluate-tlu-b,w-recref-tlu-b,w-transfer-tlu-b,w-clearinit-tlu-b,ml,w-assign-tlu-a,w-assigntemp-tlu-a,w-round-tlu-a,w-varwriteback-tlu-a,w-evaluate-tlu-a,w-recref-tlu-a,w-transfer-tlu-a,w-clearinit-tlu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlu-p:r=tap rt=No ta=1;round-tlu-p:line=6.67 total=20/2 saved=20;varwriteback-tlu-p:r=wbp/21;evaluate-tlu-p:r=7/evp/12/3 ok=No;recref-tlu-p:open=u1 set=rrp;transfer-tlu-p:r=1/v1/10;clearinit-tlu-p:clear=0//[] init=1//0;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlu-b:r=tab rt=No ta=1;round-tlu-b:line=6.67 total=20/2 saved=20;varwriteback-tlu-b:r=wbb/21;evaluate-tlu-b:r=7/evb/12/3 ok=No;recref-tlu-b:open=u1 set=rrb;transfer-tlu-b:r=1/v1/10;clearinit-tlu-b:clear=0//[] init=1//0;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlu-a:r=taa rt=No ta=1;round-tlu-a:line=6.67 total=20/2 saved=20;varwriteback-tlu-a:r=wba/21;evaluate-tlu-a:r=7/eva/12/3 ok=No;recref-tlu-a:open=u1 set=rra;transfer-tlu-a:r=1/v1/10;clearinit-tlu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalU_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tlu-p,x-assigntemp-tlu-p,x-round-tlu-p,x-varwriteback-tlu-p,x-evaluate-tlu-p,x-recref-tlu-p,x-transfer-tlu-p,x-clearinit-tlu-p,mf,x-assign-tlu-b,x-assigntemp-tlu-b,x-round-tlu-b,x-varwriteback-tlu-b,x-evaluate-tlu-b,x-recref-tlu-b,x-transfer-tlu-b,x-clearinit-tlu-b,mf,x-assign-tlu-a,x-assigntemp-tlu-a,x-round-tlu-a,x-varwriteback-tlu-a,x-evaluate-tlu-a,x-recref-tlu-a,x-transfer-tlu-a,x-clearinit-tlu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1211/21;assigntemp-tlu-p:r=tap rt=No ta=1 db=1221/21;round-tlu-p:line=6.67 total=20/2 saved=20 db=1231/21;varwriteback-tlu-p:r=wbp/21 db=1241/22;evaluate-tlu-p:r=7/evp/12/3 ok=No db=1251/13;recref-tlu-p:open=u1 set=rrp db=1261/21;transfer-tlu-p:r=1/v1/10 db=1271/11;clearinit-tlu-p:clear=0//[] init=1//0 db=1281/1;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1212/21;assigntemp-tlu-b:r=tab rt=No ta=1 db=1222/21;round-tlu-b:line=6.67 total=20/2 saved=20 db=1232/21;varwriteback-tlu-b:r=wbb/21 db=1242/22;evaluate-tlu-b:r=7/evb/12/3 ok=No db=1252/13;recref-tlu-b:open=u1 set=rrb db=1262/21;transfer-tlu-b:r=1/v1/10 db=1272/11;clearinit-tlu-b:clear=0//[] init=1//0 db=1282/1;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1213/21;assigntemp-tlu-a:r=taa rt=No ta=1 db=1223/21;round-tlu-a:line=6.67 total=20/2 saved=20 db=1233/21;varwriteback-tlu-a:r=wba/21 db=1243/22;evaluate-tlu-a:r=7/eva/12/3 ok=No db=1253/13;recref-tlu-a:open=u1 set=rra db=1263/21;transfer-tlu-a:r=1/v1/10 db=1273/11;clearinit-tlu-a:clear=0//[] init=1//0 db=1283/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalU_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tlu-p,x-assigntemp-tlu-p,x-round-tlu-p,x-varwriteback-tlu-p,x-evaluate-tlu-p,x-recref-tlu-p,x-transfer-tlu-p,x-clearinit-tlu-p,mf,x-assign-tlu-b,x-assigntemp-tlu-b,x-round-tlu-b,x-varwriteback-tlu-b,x-evaluate-tlu-b,x-recref-tlu-b,x-transfer-tlu-b,x-clearinit-tlu-b,ml,x-assign-tlu-a,x-assigntemp-tlu-a,x-round-tlu-a,x-varwriteback-tlu-a,x-evaluate-tlu-a,x-recref-tlu-a,x-transfer-tlu-a,x-clearinit-tlu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1211/21;assigntemp-tlu-p:r=tap rt=No ta=1 db=1221/21;round-tlu-p:line=6.67 total=20/2 saved=20 db=1231/21;varwriteback-tlu-p:r=wbp/21 db=1241/22;evaluate-tlu-p:r=7/evp/12/3 ok=No db=1251/13;recref-tlu-p:open=u1 set=rrp db=1261/21;transfer-tlu-p:r=1/v1/10 db=1271/11;clearinit-tlu-p:clear=0//[] init=1//0 db=1281/1;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1212/21;assigntemp-tlu-b:r=tab rt=No ta=1 db=1222/21;round-tlu-b:line=6.67 total=20/2 saved=20 db=1232/21;varwriteback-tlu-b:r=wbb/21 db=1242/22;evaluate-tlu-b:r=7/evb/12/3 ok=No db=1252/13;recref-tlu-b:open=u1 set=rrb db=1262/21;transfer-tlu-b:r=1/v1/10 db=1272/11;clearinit-tlu-b:clear=0//[] init=1//0 db=1282/1;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1213/21;assigntemp-tlu-a:r=taa rt=No ta=1 db=1223/21;round-tlu-a:line=6.67 total=20/2 saved=20 db=1233/21;varwriteback-tlu-a:r=wba/21 db=1243/22;evaluate-tlu-a:r=7/eva/12/3 ok=No db=1253/13;recref-tlu-a:open=u1 set=rra db=1263/21;transfer-tlu-a:r=1/v1/10 db=1273/11;clearinit-tlu-a:clear=0//[] init=1//0 db=1283/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalU_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tlu-p,x-assigntemp-tlu-p,x-round-tlu-p,x-varwriteback-tlu-p,x-evaluate-tlu-p,x-recref-tlu-p,x-transfer-tlu-p,x-clearinit-tlu-p,mf,x-assign-tlu-b,x-assigntemp-tlu-b,x-round-tlu-b,x-varwriteback-tlu-b,x-evaluate-tlu-b,x-recref-tlu-b,x-transfer-tlu-b,x-clearinit-tlu-b,mf,x-assign-tlu-a,x-assigntemp-tlu-a,x-round-tlu-a,x-varwriteback-tlu-a,x-evaluate-tlu-a,x-recref-tlu-a,x-transfer-tlu-a,x-clearinit-tlu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1211/21;assigntemp-tlu-p:r=tap rt=No ta=1 db=1221/21;round-tlu-p:line=6.67 total=20/2 saved=20 db=1231/21;varwriteback-tlu-p:r=wbp/21 db=1241/22;evaluate-tlu-p:r=7/evp/12/3 ok=No db=1251/13;recref-tlu-p:open=u1 set=rrp db=1261/21;transfer-tlu-p:r=1/v1/10 db=1271/11;clearinit-tlu-p:clear=0//[] init=1//0 db=1281/1;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1212/21;assigntemp-tlu-b:r=tab rt=No ta=1 db=1222/21;round-tlu-b:line=6.67 total=20/2 saved=20 db=1232/21;varwriteback-tlu-b:r=wbb/21 db=1242/22;evaluate-tlu-b:r=7/evb/12/3 ok=No db=1252/13;recref-tlu-b:open=u1 set=rrb db=1262/21;transfer-tlu-b:r=1/v1/10 db=1272/11;clearinit-tlu-b:clear=0//[] init=1//0 db=1282/1;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1213/21;assigntemp-tlu-a:r=taa rt=No ta=1 db=1223/21;round-tlu-a:line=6.67 total=20/2 saved=20 db=1233/21;varwriteback-tlu-a:r=wba/21 db=1243/22;evaluate-tlu-a:r=7/eva/12/3 ok=No db=1253/13;recref-tlu-a:open=u1 set=rra db=1263/21;transfer-tlu-a:r=1/v1/10 db=1273/11;clearinit-tlu-a:clear=0//[] init=1//0 db=1283/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecLocalU_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tlu-p,x-assigntemp-tlu-p,x-round-tlu-p,x-varwriteback-tlu-p,x-evaluate-tlu-p,x-recref-tlu-p,x-transfer-tlu-p,x-clearinit-tlu-p,mf,x-assign-tlu-b,x-assigntemp-tlu-b,x-round-tlu-b,x-varwriteback-tlu-b,x-evaluate-tlu-b,x-recref-tlu-b,x-transfer-tlu-b,x-clearinit-tlu-b,ml,x-assign-tlu-a,x-assigntemp-tlu-a,x-round-tlu-a,x-varwriteback-tlu-a,x-evaluate-tlu-a,x-recref-tlu-a,x-transfer-tlu-a,x-clearinit-tlu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=25;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1211/21;assigntemp-tlu-p:r=tap rt=No ta=1 db=1221/21;round-tlu-p:line=6.67 total=20/2 saved=20 db=1231/21;varwriteback-tlu-p:r=wbp/21 db=1241/22;evaluate-tlu-p:r=7/evp/12/3 ok=No db=1251/13;recref-tlu-p:open=u1 set=rrp db=1261/21;transfer-tlu-p:r=1/v1/10 db=1271/11;clearinit-tlu-p:clear=0//[] init=1//0 db=1281/1;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1212/21;assigntemp-tlu-b:r=tab rt=No ta=1 db=1222/21;round-tlu-b:line=6.67 total=20/2 saved=20 db=1232/21;varwriteback-tlu-b:r=wbb/21 db=1242/22;evaluate-tlu-b:r=7/evb/12/3 ok=No db=1252/13;recref-tlu-b:open=u1 set=rrb db=1262/21;transfer-tlu-b:r=1/v1/10 db=1272/11;clearinit-tlu-b:clear=0//[] init=1//0 db=1282/1;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1213/21;assigntemp-tlu-a:r=taa rt=No ta=1 db=1223/21;round-tlu-a:line=6.67 total=20/2 saved=20 db=1233/21;varwriteback-tlu-a:r=wba/21 db=1243/22;evaluate-tlu-a:r=7/eva/12/3 ok=No db=1253/13;recref-tlu-a:open=u1 set=rra db=1263/21;transfer-tlu-a:r=1/v1/10 db=1273/11;clearinit-tlu-a:clear=0//[] init=1//0 db=1283/1;');
        Observer.Expect('caller rows', 'after v=1 u=25');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=25 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalV_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tgv-p,w-assigntemp-tgv-p,w-round-tgv-p,w-varwriteback-tgv-p,w-evaluate-tgv-p,w-recref-tgv-p,w-transfer-tgv-p,w-clearinit-tgv-p,mf,w-assign-tgv-b,w-assigntemp-tgv-b,w-round-tgv-b,w-varwriteback-tgv-b,w-evaluate-tgv-b,w-recref-tgv-b,w-transfer-tgv-b,w-clearinit-tgv-b,mf,w-assign-tgv-a,w-assigntemp-tgv-a,w-round-tgv-a,w-varwriteback-tgv-a,w-evaluate-tgv-a,w-recref-tgv-a,w-transfer-tgv-a,w-clearinit-tgv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgv-p:r=tap rt=No ta=1;round-tgv-p:line=3.33 total=20/2 saved=10;varwriteback-tgv-p:r=wbp/11;evaluate-tgv-p:r=7/evp/12/3 ok=No;recref-tgv-p:open=v1 set=rrp;transfer-tgv-p:r=1/u1/20;clearinit-tgv-p:clear=0//[] init=1//0;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgv-b:r=tab rt=No ta=1;round-tgv-b:line=3.33 total=20/2 saved=10;varwriteback-tgv-b:r=wbb/11;evaluate-tgv-b:r=7/evb/12/3 ok=No;recref-tgv-b:open=v1 set=rrb;transfer-tgv-b:r=1/u1/20;clearinit-tgv-b:clear=0//[] init=1//0;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgv-a:r=taa rt=No ta=1;round-tgv-a:line=3.33 total=20/2 saved=10;varwriteback-tgv-a:r=wba/11;evaluate-tgv-a:r=7/eva/12/3 ok=No;recref-tgv-a:open=v1 set=rra;transfer-tgv-a:r=1/u1/20;clearinit-tgv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalV_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tgv-p,w-assigntemp-tgv-p,w-round-tgv-p,w-varwriteback-tgv-p,w-evaluate-tgv-p,w-recref-tgv-p,w-transfer-tgv-p,w-clearinit-tgv-p,mf,w-assign-tgv-b,w-assigntemp-tgv-b,w-round-tgv-b,w-varwriteback-tgv-b,w-evaluate-tgv-b,w-recref-tgv-b,w-transfer-tgv-b,w-clearinit-tgv-b,ml,w-assign-tgv-a,w-assigntemp-tgv-a,w-round-tgv-a,w-varwriteback-tgv-a,w-evaluate-tgv-a,w-recref-tgv-a,w-transfer-tgv-a,w-clearinit-tgv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgv-p:r=tap rt=No ta=1;round-tgv-p:line=3.33 total=20/2 saved=10;varwriteback-tgv-p:r=wbp/11;evaluate-tgv-p:r=7/evp/12/3 ok=No;recref-tgv-p:open=v1 set=rrp;transfer-tgv-p:r=1/u1/20;clearinit-tgv-p:clear=0//[] init=1//0;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgv-b:r=tab rt=No ta=1;round-tgv-b:line=3.33 total=20/2 saved=10;varwriteback-tgv-b:r=wbb/11;evaluate-tgv-b:r=7/evb/12/3 ok=No;recref-tgv-b:open=v1 set=rrb;transfer-tgv-b:r=1/u1/20;clearinit-tgv-b:clear=0//[] init=1//0;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgv-a:r=taa rt=No ta=1;round-tgv-a:line=3.33 total=20/2 saved=10;varwriteback-tgv-a:r=wba/11;evaluate-tgv-a:r=7/eva/12/3 ok=No;recref-tgv-a:open=v1 set=rra;transfer-tgv-a:r=1/u1/20;clearinit-tgv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalV_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tgv-p,w-assigntemp-tgv-p,w-round-tgv-p,w-varwriteback-tgv-p,w-evaluate-tgv-p,w-recref-tgv-p,w-transfer-tgv-p,w-clearinit-tgv-p,mf,w-assign-tgv-b,w-assigntemp-tgv-b,w-round-tgv-b,w-varwriteback-tgv-b,w-evaluate-tgv-b,w-recref-tgv-b,w-transfer-tgv-b,w-clearinit-tgv-b,mf,w-assign-tgv-a,w-assigntemp-tgv-a,w-round-tgv-a,w-varwriteback-tgv-a,w-evaluate-tgv-a,w-recref-tgv-a,w-transfer-tgv-a,w-clearinit-tgv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgv-p:r=tap rt=No ta=1;round-tgv-p:line=3.33 total=20/2 saved=10;varwriteback-tgv-p:r=wbp/11;evaluate-tgv-p:r=7/evp/12/3 ok=No;recref-tgv-p:open=v1 set=rrp;transfer-tgv-p:r=1/u1/20;clearinit-tgv-p:clear=0//[] init=1//0;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgv-b:r=tab rt=No ta=1;round-tgv-b:line=3.33 total=20/2 saved=10;varwriteback-tgv-b:r=wbb/11;evaluate-tgv-b:r=7/evb/12/3 ok=No;recref-tgv-b:open=v1 set=rrb;transfer-tgv-b:r=1/u1/20;clearinit-tgv-b:clear=0//[] init=1//0;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgv-a:r=taa rt=No ta=1;round-tgv-a:line=3.33 total=20/2 saved=10;varwriteback-tgv-a:r=wba/11;evaluate-tgv-a:r=7/eva/12/3 ok=No;recref-tgv-a:open=v1 set=rra;transfer-tgv-a:r=1/u1/20;clearinit-tgv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalV_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tgv-p,w-assigntemp-tgv-p,w-round-tgv-p,w-varwriteback-tgv-p,w-evaluate-tgv-p,w-recref-tgv-p,w-transfer-tgv-p,w-clearinit-tgv-p,mf,w-assign-tgv-b,w-assigntemp-tgv-b,w-round-tgv-b,w-varwriteback-tgv-b,w-evaluate-tgv-b,w-recref-tgv-b,w-transfer-tgv-b,w-clearinit-tgv-b,ml,w-assign-tgv-a,w-assigntemp-tgv-a,w-round-tgv-a,w-varwriteback-tgv-a,w-evaluate-tgv-a,w-recref-tgv-a,w-transfer-tgv-a,w-clearinit-tgv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgv-p:r=tap rt=No ta=1;round-tgv-p:line=3.33 total=20/2 saved=10;varwriteback-tgv-p:r=wbp/11;evaluate-tgv-p:r=7/evp/12/3 ok=No;recref-tgv-p:open=v1 set=rrp;transfer-tgv-p:r=1/u1/20;clearinit-tgv-p:clear=0//[] init=1//0;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgv-b:r=tab rt=No ta=1;round-tgv-b:line=3.33 total=20/2 saved=10;varwriteback-tgv-b:r=wbb/11;evaluate-tgv-b:r=7/evb/12/3 ok=No;recref-tgv-b:open=v1 set=rrb;transfer-tgv-b:r=1/u1/20;clearinit-tgv-b:clear=0//[] init=1//0;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgv-a:r=taa rt=No ta=1;round-tgv-a:line=3.33 total=20/2 saved=10;varwriteback-tgv-a:r=wba/11;evaluate-tgv-a:r=7/eva/12/3 ok=No;recref-tgv-a:open=v1 set=rra;transfer-tgv-a:r=1/u1/20;clearinit-tgv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalV_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tgv-p,x-assigntemp-tgv-p,x-round-tgv-p,x-varwriteback-tgv-p,x-evaluate-tgv-p,x-recref-tgv-p,x-transfer-tgv-p,x-clearinit-tgv-p,mf,x-assign-tgv-b,x-assigntemp-tgv-b,x-round-tgv-b,x-varwriteback-tgv-b,x-evaluate-tgv-b,x-recref-tgv-b,x-transfer-tgv-b,x-clearinit-tgv-b,mf,x-assign-tgv-a,x-assigntemp-tgv-a,x-round-tgv-a,x-varwriteback-tgv-a,x-evaluate-tgv-a,x-recref-tgv-a,x-transfer-tgv-a,x-clearinit-tgv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1311/11;assigntemp-tgv-p:r=tap rt=No ta=1 db=1321/11;round-tgv-p:line=3.33 total=21/2 saved=10 db=1331/22;varwriteback-tgv-p:r=wbp/11 db=1341/12;evaluate-tgv-p:r=7/evp/12/3 ok=No db=1351/13;recref-tgv-p:open=v1 set=rrp db=1361/11;transfer-tgv-p:r=1/u1/20 db=1371/21;clearinit-tgv-p:clear=0//[] init=1//0 db=1381/1;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1312/11;assigntemp-tgv-b:r=tab rt=No ta=1 db=1322/11;round-tgv-b:line=3.33 total=21/2 saved=10 db=1332/22;varwriteback-tgv-b:r=wbb/11 db=1342/12;evaluate-tgv-b:r=7/evb/12/3 ok=No db=1352/13;recref-tgv-b:open=v1 set=rrb db=1362/11;transfer-tgv-b:r=1/u1/20 db=1372/21;clearinit-tgv-b:clear=0//[] init=1//0 db=1382/1;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1313/11;assigntemp-tgv-a:r=taa rt=No ta=1 db=1323/11;round-tgv-a:line=3.33 total=21/2 saved=10 db=1333/22;varwriteback-tgv-a:r=wba/11 db=1343/12;evaluate-tgv-a:r=7/eva/12/3 ok=No db=1353/13;recref-tgv-a:open=v1 set=rra db=1363/11;transfer-tgv-a:r=1/u1/20 db=1373/21;clearinit-tgv-a:clear=0//[] init=1//0 db=1383/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalV_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tgv-p,x-assigntemp-tgv-p,x-round-tgv-p,x-varwriteback-tgv-p,x-evaluate-tgv-p,x-recref-tgv-p,x-transfer-tgv-p,x-clearinit-tgv-p,mf,x-assign-tgv-b,x-assigntemp-tgv-b,x-round-tgv-b,x-varwriteback-tgv-b,x-evaluate-tgv-b,x-recref-tgv-b,x-transfer-tgv-b,x-clearinit-tgv-b,ml,x-assign-tgv-a,x-assigntemp-tgv-a,x-round-tgv-a,x-varwriteback-tgv-a,x-evaluate-tgv-a,x-recref-tgv-a,x-transfer-tgv-a,x-clearinit-tgv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1311/11;assigntemp-tgv-p:r=tap rt=No ta=1 db=1321/11;round-tgv-p:line=3.33 total=21/2 saved=10 db=1331/22;varwriteback-tgv-p:r=wbp/11 db=1341/12;evaluate-tgv-p:r=7/evp/12/3 ok=No db=1351/13;recref-tgv-p:open=v1 set=rrp db=1361/11;transfer-tgv-p:r=1/u1/20 db=1371/21;clearinit-tgv-p:clear=0//[] init=1//0 db=1381/1;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1312/11;assigntemp-tgv-b:r=tab rt=No ta=1 db=1322/11;round-tgv-b:line=3.33 total=21/2 saved=10 db=1332/22;varwriteback-tgv-b:r=wbb/11 db=1342/12;evaluate-tgv-b:r=7/evb/12/3 ok=No db=1352/13;recref-tgv-b:open=v1 set=rrb db=1362/11;transfer-tgv-b:r=1/u1/20 db=1372/21;clearinit-tgv-b:clear=0//[] init=1//0 db=1382/1;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1313/11;assigntemp-tgv-a:r=taa rt=No ta=1 db=1323/11;round-tgv-a:line=3.33 total=21/2 saved=10 db=1333/22;varwriteback-tgv-a:r=wba/11 db=1343/12;evaluate-tgv-a:r=7/eva/12/3 ok=No db=1353/13;recref-tgv-a:open=v1 set=rra db=1363/11;transfer-tgv-a:r=1/u1/20 db=1373/21;clearinit-tgv-a:clear=0//[] init=1//0 db=1383/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalV_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tgv-p,x-assigntemp-tgv-p,x-round-tgv-p,x-varwriteback-tgv-p,x-evaluate-tgv-p,x-recref-tgv-p,x-transfer-tgv-p,x-clearinit-tgv-p,mf,x-assign-tgv-b,x-assigntemp-tgv-b,x-round-tgv-b,x-varwriteback-tgv-b,x-evaluate-tgv-b,x-recref-tgv-b,x-transfer-tgv-b,x-clearinit-tgv-b,mf,x-assign-tgv-a,x-assigntemp-tgv-a,x-round-tgv-a,x-varwriteback-tgv-a,x-evaluate-tgv-a,x-recref-tgv-a,x-transfer-tgv-a,x-clearinit-tgv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1311/11;assigntemp-tgv-p:r=tap rt=No ta=1 db=1321/11;round-tgv-p:line=3.33 total=21/2 saved=10 db=1331/22;varwriteback-tgv-p:r=wbp/11 db=1341/12;evaluate-tgv-p:r=7/evp/12/3 ok=No db=1351/13;recref-tgv-p:open=v1 set=rrp db=1361/11;transfer-tgv-p:r=1/u1/20 db=1371/21;clearinit-tgv-p:clear=0//[] init=1//0 db=1381/1;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1312/11;assigntemp-tgv-b:r=tab rt=No ta=1 db=1322/11;round-tgv-b:line=3.33 total=21/2 saved=10 db=1332/22;varwriteback-tgv-b:r=wbb/11 db=1342/12;evaluate-tgv-b:r=7/evb/12/3 ok=No db=1352/13;recref-tgv-b:open=v1 set=rrb db=1362/11;transfer-tgv-b:r=1/u1/20 db=1372/21;clearinit-tgv-b:clear=0//[] init=1//0 db=1382/1;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1313/11;assigntemp-tgv-a:r=taa rt=No ta=1 db=1323/11;round-tgv-a:line=3.33 total=21/2 saved=10 db=1333/22;varwriteback-tgv-a:r=wba/11 db=1343/12;evaluate-tgv-a:r=7/eva/12/3 ok=No db=1353/13;recref-tgv-a:open=v1 set=rra db=1363/11;transfer-tgv-a:r=1/u1/20 db=1373/21;clearinit-tgv-a:clear=0//[] init=1//0 db=1383/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalV_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tgv-p,x-assigntemp-tgv-p,x-round-tgv-p,x-varwriteback-tgv-p,x-evaluate-tgv-p,x-recref-tgv-p,x-transfer-tgv-p,x-clearinit-tgv-p,mf,x-assign-tgv-b,x-assigntemp-tgv-b,x-round-tgv-b,x-varwriteback-tgv-b,x-evaluate-tgv-b,x-recref-tgv-b,x-transfer-tgv-b,x-clearinit-tgv-b,ml,x-assign-tgv-a,x-assigntemp-tgv-a,x-round-tgv-a,x-varwriteback-tgv-a,x-evaluate-tgv-a,x-recref-tgv-a,x-transfer-tgv-a,x-clearinit-tgv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=25 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1311/11;assigntemp-tgv-p:r=tap rt=No ta=1 db=1321/11;round-tgv-p:line=3.33 total=21/2 saved=10 db=1331/22;varwriteback-tgv-p:r=wbp/11 db=1341/12;evaluate-tgv-p:r=7/evp/12/3 ok=No db=1351/13;recref-tgv-p:open=v1 set=rrp db=1361/11;transfer-tgv-p:r=1/u1/20 db=1371/21;clearinit-tgv-p:clear=0//[] init=1//0 db=1381/1;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1312/11;assigntemp-tgv-b:r=tab rt=No ta=1 db=1322/11;round-tgv-b:line=3.33 total=21/2 saved=10 db=1332/22;varwriteback-tgv-b:r=wbb/11 db=1342/12;evaluate-tgv-b:r=7/evb/12/3 ok=No db=1352/13;recref-tgv-b:open=v1 set=rrb db=1362/11;transfer-tgv-b:r=1/u1/20 db=1372/21;clearinit-tgv-b:clear=0//[] init=1//0 db=1382/1;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1313/11;assigntemp-tgv-a:r=taa rt=No ta=1 db=1323/11;round-tgv-a:line=3.33 total=21/2 saved=10 db=1333/22;varwriteback-tgv-a:r=wba/11 db=1343/12;evaluate-tgv-a:r=7/eva/12/3 ok=No db=1353/13;recref-tgv-a:open=v1 set=rra db=1363/11;transfer-tgv-a:r=1/u1/20 db=1373/21;clearinit-tgv-a:clear=0//[] init=1//0 db=1383/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalU_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tgu-p,w-assigntemp-tgu-p,w-round-tgu-p,w-varwriteback-tgu-p,w-evaluate-tgu-p,w-recref-tgu-p,w-transfer-tgu-p,w-clearinit-tgu-p,mf,w-assign-tgu-b,w-assigntemp-tgu-b,w-round-tgu-b,w-varwriteback-tgu-b,w-evaluate-tgu-b,w-recref-tgu-b,w-transfer-tgu-b,w-clearinit-tgu-b,mf,w-assign-tgu-a,w-assigntemp-tgu-a,w-round-tgu-a,w-varwriteback-tgu-a,w-evaluate-tgu-a,w-recref-tgu-a,w-transfer-tgu-a,w-clearinit-tgu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgu-p:r=tap rt=No ta=1;round-tgu-p:line=6.67 total=40/2 saved=20;varwriteback-tgu-p:r=wbp/21;evaluate-tgu-p:r=7/evp/12/3 ok=No;recref-tgu-p:open=u1 set=rrp;transfer-tgu-p:r=1/v1/10;clearinit-tgu-p:clear=0//[] init=1//0;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgu-b:r=tab rt=No ta=1;round-tgu-b:line=6.67 total=40/2 saved=20;varwriteback-tgu-b:r=wbb/21;evaluate-tgu-b:r=7/evb/12/3 ok=No;recref-tgu-b:open=u1 set=rrb;transfer-tgu-b:r=1/v1/10;clearinit-tgu-b:clear=0//[] init=1//0;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgu-a:r=taa rt=No ta=1;round-tgu-a:line=6.67 total=40/2 saved=20;varwriteback-tgu-a:r=wba/21;evaluate-tgu-a:r=7/eva/12/3 ok=No;recref-tgu-a:open=u1 set=rra;transfer-tgu-a:r=1/v1/10;clearinit-tgu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalU_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tgu-p,w-assigntemp-tgu-p,w-round-tgu-p,w-varwriteback-tgu-p,w-evaluate-tgu-p,w-recref-tgu-p,w-transfer-tgu-p,w-clearinit-tgu-p,mf,w-assign-tgu-b,w-assigntemp-tgu-b,w-round-tgu-b,w-varwriteback-tgu-b,w-evaluate-tgu-b,w-recref-tgu-b,w-transfer-tgu-b,w-clearinit-tgu-b,ml,w-assign-tgu-a,w-assigntemp-tgu-a,w-round-tgu-a,w-varwriteback-tgu-a,w-evaluate-tgu-a,w-recref-tgu-a,w-transfer-tgu-a,w-clearinit-tgu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgu-p:r=tap rt=No ta=1;round-tgu-p:line=6.67 total=40/2 saved=20;varwriteback-tgu-p:r=wbp/21;evaluate-tgu-p:r=7/evp/12/3 ok=No;recref-tgu-p:open=u1 set=rrp;transfer-tgu-p:r=1/v1/10;clearinit-tgu-p:clear=0//[] init=1//0;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgu-b:r=tab rt=No ta=1;round-tgu-b:line=6.67 total=40/2 saved=20;varwriteback-tgu-b:r=wbb/21;evaluate-tgu-b:r=7/evb/12/3 ok=No;recref-tgu-b:open=u1 set=rrb;transfer-tgu-b:r=1/v1/10;clearinit-tgu-b:clear=0//[] init=1//0;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgu-a:r=taa rt=No ta=1;round-tgu-a:line=6.67 total=40/2 saved=20;varwriteback-tgu-a:r=wba/21;evaluate-tgu-a:r=7/eva/12/3 ok=No;recref-tgu-a:open=u1 set=rra;transfer-tgu-a:r=1/v1/10;clearinit-tgu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalU_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tgu-p,w-assigntemp-tgu-p,w-round-tgu-p,w-varwriteback-tgu-p,w-evaluate-tgu-p,w-recref-tgu-p,w-transfer-tgu-p,w-clearinit-tgu-p,mf,w-assign-tgu-b,w-assigntemp-tgu-b,w-round-tgu-b,w-varwriteback-tgu-b,w-evaluate-tgu-b,w-recref-tgu-b,w-transfer-tgu-b,w-clearinit-tgu-b,mf,w-assign-tgu-a,w-assigntemp-tgu-a,w-round-tgu-a,w-varwriteback-tgu-a,w-evaluate-tgu-a,w-recref-tgu-a,w-transfer-tgu-a,w-clearinit-tgu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgu-p:r=tap rt=No ta=1;round-tgu-p:line=6.67 total=40/2 saved=20;varwriteback-tgu-p:r=wbp/21;evaluate-tgu-p:r=7/evp/12/3 ok=No;recref-tgu-p:open=u1 set=rrp;transfer-tgu-p:r=1/v1/10;clearinit-tgu-p:clear=0//[] init=1//0;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgu-b:r=tab rt=No ta=1;round-tgu-b:line=6.67 total=40/2 saved=20;varwriteback-tgu-b:r=wbb/21;evaluate-tgu-b:r=7/evb/12/3 ok=No;recref-tgu-b:open=u1 set=rrb;transfer-tgu-b:r=1/v1/10;clearinit-tgu-b:clear=0//[] init=1//0;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgu-a:r=taa rt=No ta=1;round-tgu-a:line=6.67 total=40/2 saved=20;varwriteback-tgu-a:r=wba/21;evaluate-tgu-a:r=7/eva/12/3 ok=No;recref-tgu-a:open=u1 set=rra;transfer-tgu-a:r=1/v1/10;clearinit-tgu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalU_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tgu-p,w-assigntemp-tgu-p,w-round-tgu-p,w-varwriteback-tgu-p,w-evaluate-tgu-p,w-recref-tgu-p,w-transfer-tgu-p,w-clearinit-tgu-p,mf,w-assign-tgu-b,w-assigntemp-tgu-b,w-round-tgu-b,w-varwriteback-tgu-b,w-evaluate-tgu-b,w-recref-tgu-b,w-transfer-tgu-b,w-clearinit-tgu-b,ml,w-assign-tgu-a,w-assigntemp-tgu-a,w-round-tgu-a,w-varwriteback-tgu-a,w-evaluate-tgu-a,w-recref-tgu-a,w-transfer-tgu-a,w-clearinit-tgu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgu-p:r=tap rt=No ta=1;round-tgu-p:line=6.67 total=40/2 saved=20;varwriteback-tgu-p:r=wbp/21;evaluate-tgu-p:r=7/evp/12/3 ok=No;recref-tgu-p:open=u1 set=rrp;transfer-tgu-p:r=1/v1/10;clearinit-tgu-p:clear=0//[] init=1//0;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgu-b:r=tab rt=No ta=1;round-tgu-b:line=6.67 total=40/2 saved=20;varwriteback-tgu-b:r=wbb/21;evaluate-tgu-b:r=7/evb/12/3 ok=No;recref-tgu-b:open=u1 set=rrb;transfer-tgu-b:r=1/v1/10;clearinit-tgu-b:clear=0//[] init=1//0;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgu-a:r=taa rt=No ta=1;round-tgu-a:line=6.67 total=40/2 saved=20;varwriteback-tgu-a:r=wba/21;evaluate-tgu-a:r=7/eva/12/3 ok=No;recref-tgu-a:open=u1 set=rra;transfer-tgu-a:r=1/v1/10;clearinit-tgu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalU_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tgu-p,x-assigntemp-tgu-p,x-round-tgu-p,x-varwriteback-tgu-p,x-evaluate-tgu-p,x-recref-tgu-p,x-transfer-tgu-p,x-clearinit-tgu-p,mf,x-assign-tgu-b,x-assigntemp-tgu-b,x-round-tgu-b,x-varwriteback-tgu-b,x-evaluate-tgu-b,x-recref-tgu-b,x-transfer-tgu-b,x-clearinit-tgu-b,mf,x-assign-tgu-a,x-assigntemp-tgu-a,x-round-tgu-a,x-varwriteback-tgu-a,x-evaluate-tgu-a,x-recref-tgu-a,x-transfer-tgu-a,x-clearinit-tgu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1411/21;assigntemp-tgu-p:r=tap rt=No ta=1 db=1421/21;round-tgu-p:line=6.67 total=41/2 saved=20 db=1431/42;varwriteback-tgu-p:r=wbp/21 db=1441/22;evaluate-tgu-p:r=7/evp/12/3 ok=No db=1451/13;recref-tgu-p:open=u1 set=rrp db=1461/21;transfer-tgu-p:r=1/v1/10 db=1471/11;clearinit-tgu-p:clear=0//[] init=1//0 db=1481/1;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1412/21;assigntemp-tgu-b:r=tab rt=No ta=1 db=1422/21;round-tgu-b:line=6.67 total=41/2 saved=20 db=1432/42;varwriteback-tgu-b:r=wbb/21 db=1442/22;evaluate-tgu-b:r=7/evb/12/3 ok=No db=1452/13;recref-tgu-b:open=u1 set=rrb db=1462/21;transfer-tgu-b:r=1/v1/10 db=1472/11;clearinit-tgu-b:clear=0//[] init=1//0 db=1482/1;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1413/21;assigntemp-tgu-a:r=taa rt=No ta=1 db=1423/21;round-tgu-a:line=6.67 total=41/2 saved=20 db=1433/42;varwriteback-tgu-a:r=wba/21 db=1443/22;evaluate-tgu-a:r=7/eva/12/3 ok=No db=1453/13;recref-tgu-a:open=u1 set=rra db=1463/21;transfer-tgu-a:r=1/v1/10 db=1473/11;clearinit-tgu-a:clear=0//[] init=1//0 db=1483/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalU_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tgu-p,x-assigntemp-tgu-p,x-round-tgu-p,x-varwriteback-tgu-p,x-evaluate-tgu-p,x-recref-tgu-p,x-transfer-tgu-p,x-clearinit-tgu-p,mf,x-assign-tgu-b,x-assigntemp-tgu-b,x-round-tgu-b,x-varwriteback-tgu-b,x-evaluate-tgu-b,x-recref-tgu-b,x-transfer-tgu-b,x-clearinit-tgu-b,ml,x-assign-tgu-a,x-assigntemp-tgu-a,x-round-tgu-a,x-varwriteback-tgu-a,x-evaluate-tgu-a,x-recref-tgu-a,x-transfer-tgu-a,x-clearinit-tgu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1411/21;assigntemp-tgu-p:r=tap rt=No ta=1 db=1421/21;round-tgu-p:line=6.67 total=41/2 saved=20 db=1431/42;varwriteback-tgu-p:r=wbp/21 db=1441/22;evaluate-tgu-p:r=7/evp/12/3 ok=No db=1451/13;recref-tgu-p:open=u1 set=rrp db=1461/21;transfer-tgu-p:r=1/v1/10 db=1471/11;clearinit-tgu-p:clear=0//[] init=1//0 db=1481/1;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1412/21;assigntemp-tgu-b:r=tab rt=No ta=1 db=1422/21;round-tgu-b:line=6.67 total=41/2 saved=20 db=1432/42;varwriteback-tgu-b:r=wbb/21 db=1442/22;evaluate-tgu-b:r=7/evb/12/3 ok=No db=1452/13;recref-tgu-b:open=u1 set=rrb db=1462/21;transfer-tgu-b:r=1/v1/10 db=1472/11;clearinit-tgu-b:clear=0//[] init=1//0 db=1482/1;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1413/21;assigntemp-tgu-a:r=taa rt=No ta=1 db=1423/21;round-tgu-a:line=6.67 total=41/2 saved=20 db=1433/42;varwriteback-tgu-a:r=wba/21 db=1443/22;evaluate-tgu-a:r=7/eva/12/3 ok=No db=1453/13;recref-tgu-a:open=u1 set=rra db=1463/21;transfer-tgu-a:r=1/v1/10 db=1473/11;clearinit-tgu-a:clear=0//[] init=1//0 db=1483/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalU_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tgu-p,x-assigntemp-tgu-p,x-round-tgu-p,x-varwriteback-tgu-p,x-evaluate-tgu-p,x-recref-tgu-p,x-transfer-tgu-p,x-clearinit-tgu-p,mf,x-assign-tgu-b,x-assigntemp-tgu-b,x-round-tgu-b,x-varwriteback-tgu-b,x-evaluate-tgu-b,x-recref-tgu-b,x-transfer-tgu-b,x-clearinit-tgu-b,mf,x-assign-tgu-a,x-assigntemp-tgu-a,x-round-tgu-a,x-varwriteback-tgu-a,x-evaluate-tgu-a,x-recref-tgu-a,x-transfer-tgu-a,x-clearinit-tgu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1411/21;assigntemp-tgu-p:r=tap rt=No ta=1 db=1421/21;round-tgu-p:line=6.67 total=41/2 saved=20 db=1431/42;varwriteback-tgu-p:r=wbp/21 db=1441/22;evaluate-tgu-p:r=7/evp/12/3 ok=No db=1451/13;recref-tgu-p:open=u1 set=rrp db=1461/21;transfer-tgu-p:r=1/v1/10 db=1471/11;clearinit-tgu-p:clear=0//[] init=1//0 db=1481/1;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1412/21;assigntemp-tgu-b:r=tab rt=No ta=1 db=1422/21;round-tgu-b:line=6.67 total=41/2 saved=20 db=1432/42;varwriteback-tgu-b:r=wbb/21 db=1442/22;evaluate-tgu-b:r=7/evb/12/3 ok=No db=1452/13;recref-tgu-b:open=u1 set=rrb db=1462/21;transfer-tgu-b:r=1/v1/10 db=1472/11;clearinit-tgu-b:clear=0//[] init=1//0 db=1482/1;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1413/21;assigntemp-tgu-a:r=taa rt=No ta=1 db=1423/21;round-tgu-a:line=6.67 total=41/2 saved=20 db=1433/42;varwriteback-tgu-a:r=wba/21 db=1443/22;evaluate-tgu-a:r=7/eva/12/3 ok=No db=1453/13;recref-tgu-a:open=u1 set=rra db=1463/21;transfer-tgu-a:r=1/v1/10 db=1473/11;clearinit-tgu-a:clear=0//[] init=1//0 db=1483/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecGlobalU_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tgu-p,x-assigntemp-tgu-p,x-round-tgu-p,x-varwriteback-tgu-p,x-evaluate-tgu-p,x-recref-tgu-p,x-transfer-tgu-p,x-clearinit-tgu-p,mf,x-assign-tgu-b,x-assigntemp-tgu-b,x-round-tgu-b,x-varwriteback-tgu-b,x-evaluate-tgu-b,x-recref-tgu-b,x-transfer-tgu-b,x-clearinit-tgu-b,ml,x-assign-tgu-a,x-assigntemp-tgu-a,x-round-tgu-a,x-varwriteback-tgu-a,x-evaluate-tgu-a,x-recref-tgu-a,x-transfer-tgu-a,x-clearinit-tgu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=25;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1411/21;assigntemp-tgu-p:r=tap rt=No ta=1 db=1421/21;round-tgu-p:line=6.67 total=41/2 saved=20 db=1431/42;varwriteback-tgu-p:r=wbp/21 db=1441/22;evaluate-tgu-p:r=7/evp/12/3 ok=No db=1451/13;recref-tgu-p:open=u1 set=rrp db=1461/21;transfer-tgu-p:r=1/v1/10 db=1471/11;clearinit-tgu-p:clear=0//[] init=1//0 db=1481/1;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1412/21;assigntemp-tgu-b:r=tab rt=No ta=1 db=1422/21;round-tgu-b:line=6.67 total=41/2 saved=20 db=1432/42;varwriteback-tgu-b:r=wbb/21 db=1442/22;evaluate-tgu-b:r=7/evb/12/3 ok=No db=1452/13;recref-tgu-b:open=u1 set=rrb db=1462/21;transfer-tgu-b:r=1/v1/10 db=1472/11;clearinit-tgu-b:clear=0//[] init=1//0 db=1482/1;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1413/21;assigntemp-tgu-a:r=taa rt=No ta=1 db=1423/21;round-tgu-a:line=6.67 total=41/2 saved=20 db=1433/42;varwriteback-tgu-a:r=wba/21 db=1443/22;evaluate-tgu-a:r=7/eva/12/3 ok=No db=1453/13;recref-tgu-a:open=u1 set=rra db=1463/21;transfer-tgu-a:r=1/v1/10 db=1473/11;clearinit-tgu-a:clear=0//[] init=1//0 db=1483/1;');
        Observer.Expect('caller rows', 'after v=1 u=25');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=25 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecMarker_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tm-p,w-assigntemp-tm-p,w-round-tm-p,w-varwriteback-tm-p,w-evaluate-tm-p,w-recref-tm-p,w-transfer-tm-p,w-clearinit-tm-p,mf,w-assign-tm-b,w-assigntemp-tm-b,w-round-tm-b,w-varwriteback-tm-b,w-evaluate-tm-b,w-recref-tm-b,w-transfer-tm-b,w-clearinit-tm-b,mf,w-assign-tm-a,w-assigntemp-tm-a,w-round-tm-a,w-varwriteback-tm-a,w-evaluate-tm-a,w-recref-tm-a,w-transfer-tm-a,w-clearinit-tm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tm-p:r=tap rt=No ta=1;round-tm-p:line=3.33 total=20/2 saved=10;varwriteback-tm-p:r=wbp/11;evaluate-tm-p:r=7/evp/12/3 ok=No;recref-tm-p:open=v1 set=rrp;transfer-tm-p:r=1/u1/20;clearinit-tm-p:clear=0//[] init=1//0;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tm-b:r=tab rt=No ta=1;round-tm-b:line=3.33 total=20/2 saved=10;varwriteback-tm-b:r=wbb/11;evaluate-tm-b:r=7/evb/12/3 ok=No;recref-tm-b:open=v1 set=rrb;transfer-tm-b:r=1/u1/20;clearinit-tm-b:clear=0//[] init=1//0;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tm-a:r=taa rt=No ta=1;round-tm-a:line=3.33 total=20/2 saved=10;varwriteback-tm-a:r=wba/11;evaluate-tm-a:r=7/eva/12/3 ok=No;recref-tm-a:open=v1 set=rra;transfer-tm-a:r=1/u1/20;clearinit-tm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecMarker_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tm-p,w-assigntemp-tm-p,w-round-tm-p,w-varwriteback-tm-p,w-evaluate-tm-p,w-recref-tm-p,w-transfer-tm-p,w-clearinit-tm-p,mf,w-assign-tm-b,w-assigntemp-tm-b,w-round-tm-b,w-varwriteback-tm-b,w-evaluate-tm-b,w-recref-tm-b,w-transfer-tm-b,w-clearinit-tm-b,ml,w-assign-tm-a,w-assigntemp-tm-a,w-round-tm-a,w-varwriteback-tm-a,w-evaluate-tm-a,w-recref-tm-a,w-transfer-tm-a,w-clearinit-tm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tm-p:r=tap rt=No ta=1;round-tm-p:line=3.33 total=20/2 saved=10;varwriteback-tm-p:r=wbp/11;evaluate-tm-p:r=7/evp/12/3 ok=No;recref-tm-p:open=v1 set=rrp;transfer-tm-p:r=1/u1/20;clearinit-tm-p:clear=0//[] init=1//0;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tm-b:r=tab rt=No ta=1;round-tm-b:line=3.33 total=20/2 saved=10;varwriteback-tm-b:r=wbb/11;evaluate-tm-b:r=7/evb/12/3 ok=No;recref-tm-b:open=v1 set=rrb;transfer-tm-b:r=1/u1/20;clearinit-tm-b:clear=0//[] init=1//0;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tm-a:r=taa rt=No ta=1;round-tm-a:line=3.33 total=20/2 saved=10;varwriteback-tm-a:r=wba/11;evaluate-tm-a:r=7/eva/12/3 ok=No;recref-tm-a:open=v1 set=rra;transfer-tm-a:r=1/u1/20;clearinit-tm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecMarker_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tm-p,w-assigntemp-tm-p,w-round-tm-p,w-varwriteback-tm-p,w-evaluate-tm-p,w-recref-tm-p,w-transfer-tm-p,w-clearinit-tm-p,mf,w-assign-tm-b,w-assigntemp-tm-b,w-round-tm-b,w-varwriteback-tm-b,w-evaluate-tm-b,w-recref-tm-b,w-transfer-tm-b,w-clearinit-tm-b,mf,w-assign-tm-a,w-assigntemp-tm-a,w-round-tm-a,w-varwriteback-tm-a,w-evaluate-tm-a,w-recref-tm-a,w-transfer-tm-a,w-clearinit-tm-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tm-p:r=tap rt=No ta=1;round-tm-p:line=3.33 total=20/2 saved=10;varwriteback-tm-p:r=wbp/11;evaluate-tm-p:r=7/evp/12/3 ok=No;recref-tm-p:open=v1 set=rrp;transfer-tm-p:r=1/u1/20;clearinit-tm-p:clear=0//[] init=1//0;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tm-b:r=tab rt=No ta=1;round-tm-b:line=3.33 total=20/2 saved=10;varwriteback-tm-b:r=wbb/11;evaluate-tm-b:r=7/evb/12/3 ok=No;recref-tm-b:open=v1 set=rrb;transfer-tm-b:r=1/u1/20;clearinit-tm-b:clear=0//[] init=1//0;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tm-a:r=taa rt=No ta=1;round-tm-a:line=3.33 total=20/2 saved=10;varwriteback-tm-a:r=wba/11;evaluate-tm-a:r=7/eva/12/3 ok=No;recref-tm-a:open=v1 set=rra;transfer-tm-a:r=1/u1/20;clearinit-tm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecMarker_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tm-p,w-assigntemp-tm-p,w-round-tm-p,w-varwriteback-tm-p,w-evaluate-tm-p,w-recref-tm-p,w-transfer-tm-p,w-clearinit-tm-p,mf,w-assign-tm-b,w-assigntemp-tm-b,w-round-tm-b,w-varwriteback-tm-b,w-evaluate-tm-b,w-recref-tm-b,w-transfer-tm-b,w-clearinit-tm-b,ml,w-assign-tm-a,w-assigntemp-tm-a,w-round-tm-a,w-varwriteback-tm-a,w-evaluate-tm-a,w-recref-tm-a,w-transfer-tm-a,w-clearinit-tm-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tm-p:r=tap rt=No ta=1;round-tm-p:line=3.33 total=20/2 saved=10;varwriteback-tm-p:r=wbp/11;evaluate-tm-p:r=7/evp/12/3 ok=No;recref-tm-p:open=v1 set=rrp;transfer-tm-p:r=1/u1/20;clearinit-tm-p:clear=0//[] init=1//0;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tm-b:r=tab rt=No ta=1;round-tm-b:line=3.33 total=20/2 saved=10;varwriteback-tm-b:r=wbb/11;evaluate-tm-b:r=7/evb/12/3 ok=No;recref-tm-b:open=v1 set=rrb;transfer-tm-b:r=1/u1/20;clearinit-tm-b:clear=0//[] init=1//0;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tm-a:r=taa rt=No ta=1;round-tm-a:line=3.33 total=20/2 saved=10;varwriteback-tm-a:r=wba/11;evaluate-tm-a:r=7/eva/12/3 ok=No;recref-tm-a:open=v1 set=rra;transfer-tm-a:r=1/u1/20;clearinit-tm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecMarker_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tm-p,x-assigntemp-tm-p,x-round-tm-p,x-varwriteback-tm-p,x-evaluate-tm-p,x-recref-tm-p,x-transfer-tm-p,x-clearinit-tm-p,mf,x-assign-tm-b,x-assigntemp-tm-b,x-round-tm-b,x-varwriteback-tm-b,x-evaluate-tm-b,x-recref-tm-b,x-transfer-tm-b,x-clearinit-tm-b,mf,x-assign-tm-a,x-assigntemp-tm-a,x-round-tm-a,x-varwriteback-tm-a,x-evaluate-tm-a,x-recref-tm-a,x-transfer-tm-a,x-clearinit-tm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1511/11;assigntemp-tm-p:r=tap rt=No ta=1 db=1521/11;round-tm-p:line=3.33 total=21/2 saved=10 db=1531/22;varwriteback-tm-p:r=wbp/11 db=1541/12;evaluate-tm-p:r=7/evp/12/3 ok=No db=1551/13;recref-tm-p:open=v1 set=rrp db=1561/11;transfer-tm-p:r=1/u1/20 db=1571/21;clearinit-tm-p:clear=0//[] init=1//0 db=1581/1;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1512/11;assigntemp-tm-b:r=tab rt=No ta=1 db=1522/11;round-tm-b:line=3.33 total=21/2 saved=10 db=1532/22;varwriteback-tm-b:r=wbb/11 db=1542/12;evaluate-tm-b:r=7/evb/12/3 ok=No db=1552/13;recref-tm-b:open=v1 set=rrb db=1562/11;transfer-tm-b:r=1/u1/20 db=1572/21;clearinit-tm-b:clear=0//[] init=1//0 db=1582/1;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1513/11;assigntemp-tm-a:r=taa rt=No ta=1 db=1523/11;round-tm-a:line=3.33 total=21/2 saved=10 db=1533/22;varwriteback-tm-a:r=wba/11 db=1543/12;evaluate-tm-a:r=7/eva/12/3 ok=No db=1553/13;recref-tm-a:open=v1 set=rra db=1563/11;transfer-tm-a:r=1/u1/20 db=1573/21;clearinit-tm-a:clear=0//[] init=1//0 db=1583/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecMarker_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tm-p,x-assigntemp-tm-p,x-round-tm-p,x-varwriteback-tm-p,x-evaluate-tm-p,x-recref-tm-p,x-transfer-tm-p,x-clearinit-tm-p,mf,x-assign-tm-b,x-assigntemp-tm-b,x-round-tm-b,x-varwriteback-tm-b,x-evaluate-tm-b,x-recref-tm-b,x-transfer-tm-b,x-clearinit-tm-b,ml,x-assign-tm-a,x-assigntemp-tm-a,x-round-tm-a,x-varwriteback-tm-a,x-evaluate-tm-a,x-recref-tm-a,x-transfer-tm-a,x-clearinit-tm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1511/11;assigntemp-tm-p:r=tap rt=No ta=1 db=1521/11;round-tm-p:line=3.33 total=21/2 saved=10 db=1531/22;varwriteback-tm-p:r=wbp/11 db=1541/12;evaluate-tm-p:r=7/evp/12/3 ok=No db=1551/13;recref-tm-p:open=v1 set=rrp db=1561/11;transfer-tm-p:r=1/u1/20 db=1571/21;clearinit-tm-p:clear=0//[] init=1//0 db=1581/1;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1512/11;assigntemp-tm-b:r=tab rt=No ta=1 db=1522/11;round-tm-b:line=3.33 total=21/2 saved=10 db=1532/22;varwriteback-tm-b:r=wbb/11 db=1542/12;evaluate-tm-b:r=7/evb/12/3 ok=No db=1552/13;recref-tm-b:open=v1 set=rrb db=1562/11;transfer-tm-b:r=1/u1/20 db=1572/21;clearinit-tm-b:clear=0//[] init=1//0 db=1582/1;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1513/11;assigntemp-tm-a:r=taa rt=No ta=1 db=1523/11;round-tm-a:line=3.33 total=21/2 saved=10 db=1533/22;varwriteback-tm-a:r=wba/11 db=1543/12;evaluate-tm-a:r=7/eva/12/3 ok=No db=1553/13;recref-tm-a:open=v1 set=rra db=1563/11;transfer-tm-a:r=1/u1/20 db=1573/21;clearinit-tm-a:clear=0//[] init=1//0 db=1583/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecMarker_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tm-p,x-assigntemp-tm-p,x-round-tm-p,x-varwriteback-tm-p,x-evaluate-tm-p,x-recref-tm-p,x-transfer-tm-p,x-clearinit-tm-p,mf,x-assign-tm-b,x-assigntemp-tm-b,x-round-tm-b,x-varwriteback-tm-b,x-evaluate-tm-b,x-recref-tm-b,x-transfer-tm-b,x-clearinit-tm-b,mf,x-assign-tm-a,x-assigntemp-tm-a,x-round-tm-a,x-varwriteback-tm-a,x-evaluate-tm-a,x-recref-tm-a,x-transfer-tm-a,x-clearinit-tm-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1511/11;assigntemp-tm-p:r=tap rt=No ta=1 db=1521/11;round-tm-p:line=3.33 total=21/2 saved=10 db=1531/22;varwriteback-tm-p:r=wbp/11 db=1541/12;evaluate-tm-p:r=7/evp/12/3 ok=No db=1551/13;recref-tm-p:open=v1 set=rrp db=1561/11;transfer-tm-p:r=1/u1/20 db=1571/21;clearinit-tm-p:clear=0//[] init=1//0 db=1581/1;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1512/11;assigntemp-tm-b:r=tab rt=No ta=1 db=1522/11;round-tm-b:line=3.33 total=21/2 saved=10 db=1532/22;varwriteback-tm-b:r=wbb/11 db=1542/12;evaluate-tm-b:r=7/evb/12/3 ok=No db=1552/13;recref-tm-b:open=v1 set=rrb db=1562/11;transfer-tm-b:r=1/u1/20 db=1572/21;clearinit-tm-b:clear=0//[] init=1//0 db=1582/1;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1513/11;assigntemp-tm-a:r=taa rt=No ta=1 db=1523/11;round-tm-a:line=3.33 total=21/2 saved=10 db=1533/22;varwriteback-tm-a:r=wba/11 db=1543/12;evaluate-tm-a:r=7/eva/12/3 ok=No db=1553/13;recref-tm-a:open=v1 set=rra db=1563/11;transfer-tm-a:r=1/u1/20 db=1573/21;clearinit-tm-a:clear=0//[] init=1//0 db=1583/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_TableRecMarker_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tm-p,x-assigntemp-tm-p,x-round-tm-p,x-varwriteback-tm-p,x-evaluate-tm-p,x-recref-tm-p,x-transfer-tm-p,x-clearinit-tm-p,mf,x-assign-tm-b,x-assigntemp-tm-b,x-round-tm-b,x-varwriteback-tm-b,x-evaluate-tm-b,x-recref-tm-b,x-transfer-tm-b,x-clearinit-tm-b,ml,x-assign-tm-a,x-assigntemp-tm-a,x-round-tm-a,x-varwriteback-tm-a,x-evaluate-tm-a,x-recref-tm-a,x-transfer-tm-a,x-clearinit-tm-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=25 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1511/11;assigntemp-tm-p:r=tap rt=No ta=1 db=1521/11;round-tm-p:line=3.33 total=21/2 saved=10 db=1531/22;varwriteback-tm-p:r=wbp/11 db=1541/12;evaluate-tm-p:r=7/evp/12/3 ok=No db=1551/13;recref-tm-p:open=v1 set=rrp db=1561/11;transfer-tm-p:r=1/u1/20 db=1571/21;clearinit-tm-p:clear=0//[] init=1//0 db=1581/1;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1512/11;assigntemp-tm-b:r=tab rt=No ta=1 db=1522/11;round-tm-b:line=3.33 total=21/2 saved=10 db=1532/22;varwriteback-tm-b:r=wbb/11 db=1542/12;evaluate-tm-b:r=7/evb/12/3 ok=No db=1552/13;recref-tm-b:open=v1 set=rrb db=1562/11;transfer-tm-b:r=1/u1/20 db=1572/21;clearinit-tm-b:clear=0//[] init=1//0 db=1582/1;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1513/11;assigntemp-tm-a:r=taa rt=No ta=1 db=1523/11;round-tm-a:line=3.33 total=21/2 saved=10 db=1533/22;varwriteback-tm-a:r=wba/11 db=1543/12;evaluate-tm-a:r=7/eva/12/3 ok=No db=1553/13;recref-tm-a:open=v1 set=rra db=1563/11;transfer-tm-a:r=1/u1/20 db=1573/21;clearinit-tm-a:clear=0//[] init=1//0 db=1583/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalMarker_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-gm-p,w-assigntemp-gm-p,w-round-gm-p,w-varwriteback-gm-p,w-evaluate-gm-p,w-recref-gm-p,w-transfer-gm-p,w-clearinit-gm-p,mf,w-assign-gm-b,w-assigntemp-gm-b,w-round-gm-b,w-varwriteback-gm-b,w-evaluate-gm-b,w-recref-gm-b,w-transfer-gm-b,w-clearinit-gm-b,mf,w-assign-gm-a,w-assigntemp-gm-a,w-round-gm-a,w-varwriteback-gm-a,w-evaluate-gm-a,w-recref-gm-a,w-transfer-gm-a,w-clearinit-gm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gm-p:r=tap rt=No ta=1;round-gm-p:line=3.33 total=20/2 saved=10;varwriteback-gm-p:r=wbp/11;evaluate-gm-p:r=7/evp/12/3 ok=No;recref-gm-p:open=v1 set=rrp;transfer-gm-p:r=1/u1/20;clearinit-gm-p:clear=0//[] init=1//0;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gm-b:r=tab rt=No ta=1;round-gm-b:line=3.33 total=20/2 saved=10;varwriteback-gm-b:r=wbb/11;evaluate-gm-b:r=7/evb/12/3 ok=No;recref-gm-b:open=v1 set=rrb;transfer-gm-b:r=1/u1/20;clearinit-gm-b:clear=0//[] init=1//0;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gm-a:r=taa rt=No ta=1;round-gm-a:line=3.33 total=20/2 saved=10;varwriteback-gm-a:r=wba/11;evaluate-gm-a:r=7/eva/12/3 ok=No;recref-gm-a:open=v1 set=rra;transfer-gm-a:r=1/u1/20;clearinit-gm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalMarker_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-gm-p,w-assigntemp-gm-p,w-round-gm-p,w-varwriteback-gm-p,w-evaluate-gm-p,w-recref-gm-p,w-transfer-gm-p,w-clearinit-gm-p,mf,w-assign-gm-b,w-assigntemp-gm-b,w-round-gm-b,w-varwriteback-gm-b,w-evaluate-gm-b,w-recref-gm-b,w-transfer-gm-b,w-clearinit-gm-b,ml,w-assign-gm-a,w-assigntemp-gm-a,w-round-gm-a,w-varwriteback-gm-a,w-evaluate-gm-a,w-recref-gm-a,w-transfer-gm-a,w-clearinit-gm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gm-p:r=tap rt=No ta=1;round-gm-p:line=3.33 total=20/2 saved=10;varwriteback-gm-p:r=wbp/11;evaluate-gm-p:r=7/evp/12/3 ok=No;recref-gm-p:open=v1 set=rrp;transfer-gm-p:r=1/u1/20;clearinit-gm-p:clear=0//[] init=1//0;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gm-b:r=tab rt=No ta=1;round-gm-b:line=3.33 total=20/2 saved=10;varwriteback-gm-b:r=wbb/11;evaluate-gm-b:r=7/evb/12/3 ok=No;recref-gm-b:open=v1 set=rrb;transfer-gm-b:r=1/u1/20;clearinit-gm-b:clear=0//[] init=1//0;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gm-a:r=taa rt=No ta=1;round-gm-a:line=3.33 total=20/2 saved=10;varwriteback-gm-a:r=wba/11;evaluate-gm-a:r=7/eva/12/3 ok=No;recref-gm-a:open=v1 set=rra;transfer-gm-a:r=1/u1/20;clearinit-gm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalMarker_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-gm-p,w-assigntemp-gm-p,w-round-gm-p,w-varwriteback-gm-p,w-evaluate-gm-p,w-recref-gm-p,w-transfer-gm-p,w-clearinit-gm-p,mf,w-assign-gm-b,w-assigntemp-gm-b,w-round-gm-b,w-varwriteback-gm-b,w-evaluate-gm-b,w-recref-gm-b,w-transfer-gm-b,w-clearinit-gm-b,mf,w-assign-gm-a,w-assigntemp-gm-a,w-round-gm-a,w-varwriteback-gm-a,w-evaluate-gm-a,w-recref-gm-a,w-transfer-gm-a,w-clearinit-gm-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gm-p:r=tap rt=No ta=1;round-gm-p:line=3.33 total=20/2 saved=10;varwriteback-gm-p:r=wbp/11;evaluate-gm-p:r=7/evp/12/3 ok=No;recref-gm-p:open=v1 set=rrp;transfer-gm-p:r=1/u1/20;clearinit-gm-p:clear=0//[] init=1//0;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gm-b:r=tab rt=No ta=1;round-gm-b:line=3.33 total=20/2 saved=10;varwriteback-gm-b:r=wbb/11;evaluate-gm-b:r=7/evb/12/3 ok=No;recref-gm-b:open=v1 set=rrb;transfer-gm-b:r=1/u1/20;clearinit-gm-b:clear=0//[] init=1//0;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gm-a:r=taa rt=No ta=1;round-gm-a:line=3.33 total=20/2 saved=10;varwriteback-gm-a:r=wba/11;evaluate-gm-a:r=7/eva/12/3 ok=No;recref-gm-a:open=v1 set=rra;transfer-gm-a:r=1/u1/20;clearinit-gm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalMarker_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-gm-p,w-assigntemp-gm-p,w-round-gm-p,w-varwriteback-gm-p,w-evaluate-gm-p,w-recref-gm-p,w-transfer-gm-p,w-clearinit-gm-p,mf,w-assign-gm-b,w-assigntemp-gm-b,w-round-gm-b,w-varwriteback-gm-b,w-evaluate-gm-b,w-recref-gm-b,w-transfer-gm-b,w-clearinit-gm-b,ml,w-assign-gm-a,w-assigntemp-gm-a,w-round-gm-a,w-varwriteback-gm-a,w-evaluate-gm-a,w-recref-gm-a,w-transfer-gm-a,w-clearinit-gm-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gm-p:r=tap rt=No ta=1;round-gm-p:line=3.33 total=20/2 saved=10;varwriteback-gm-p:r=wbp/11;evaluate-gm-p:r=7/evp/12/3 ok=No;recref-gm-p:open=v1 set=rrp;transfer-gm-p:r=1/u1/20;clearinit-gm-p:clear=0//[] init=1//0;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gm-b:r=tab rt=No ta=1;round-gm-b:line=3.33 total=20/2 saved=10;varwriteback-gm-b:r=wbb/11;evaluate-gm-b:r=7/evb/12/3 ok=No;recref-gm-b:open=v1 set=rrb;transfer-gm-b:r=1/u1/20;clearinit-gm-b:clear=0//[] init=1//0;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gm-a:r=taa rt=No ta=1;round-gm-a:line=3.33 total=20/2 saved=10;varwriteback-gm-a:r=wba/11;evaluate-gm-a:r=7/eva/12/3 ok=No;recref-gm-a:open=v1 set=rra;transfer-gm-a:r=1/u1/20;clearinit-gm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalMarker_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-gm-p,x-assigntemp-gm-p,x-round-gm-p,x-varwriteback-gm-p,x-evaluate-gm-p,x-recref-gm-p,x-transfer-gm-p,x-clearinit-gm-p,mf,x-assign-gm-b,x-assigntemp-gm-b,x-round-gm-b,x-varwriteback-gm-b,x-evaluate-gm-b,x-recref-gm-b,x-transfer-gm-b,x-clearinit-gm-b,mf,x-assign-gm-a,x-assigntemp-gm-a,x-round-gm-a,x-varwriteback-gm-a,x-evaluate-gm-a,x-recref-gm-a,x-transfer-gm-a,x-clearinit-gm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1611/11;assigntemp-gm-p:r=tap rt=No ta=1 db=1621/11;round-gm-p:line=3.33 total=21/2 saved=10 db=1631/22;varwriteback-gm-p:r=wbp/11 db=1641/12;evaluate-gm-p:r=7/evp/12/3 ok=No db=1651/13;recref-gm-p:open=v1 set=rrp db=1661/11;transfer-gm-p:r=1/u1/20 db=1671/21;clearinit-gm-p:clear=0//[] init=1//0 db=1681/1;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1612/11;assigntemp-gm-b:r=tab rt=No ta=1 db=1622/11;round-gm-b:line=3.33 total=21/2 saved=10 db=1632/22;varwriteback-gm-b:r=wbb/11 db=1642/12;evaluate-gm-b:r=7/evb/12/3 ok=No db=1652/13;recref-gm-b:open=v1 set=rrb db=1662/11;transfer-gm-b:r=1/u1/20 db=1672/21;clearinit-gm-b:clear=0//[] init=1//0 db=1682/1;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1613/11;assigntemp-gm-a:r=taa rt=No ta=1 db=1623/11;round-gm-a:line=3.33 total=21/2 saved=10 db=1633/22;varwriteback-gm-a:r=wba/11 db=1643/12;evaluate-gm-a:r=7/eva/12/3 ok=No db=1653/13;recref-gm-a:open=v1 set=rra db=1663/11;transfer-gm-a:r=1/u1/20 db=1673/21;clearinit-gm-a:clear=0//[] init=1//0 db=1683/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalMarker_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-gm-p,x-assigntemp-gm-p,x-round-gm-p,x-varwriteback-gm-p,x-evaluate-gm-p,x-recref-gm-p,x-transfer-gm-p,x-clearinit-gm-p,mf,x-assign-gm-b,x-assigntemp-gm-b,x-round-gm-b,x-varwriteback-gm-b,x-evaluate-gm-b,x-recref-gm-b,x-transfer-gm-b,x-clearinit-gm-b,ml,x-assign-gm-a,x-assigntemp-gm-a,x-round-gm-a,x-varwriteback-gm-a,x-evaluate-gm-a,x-recref-gm-a,x-transfer-gm-a,x-clearinit-gm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1611/11;assigntemp-gm-p:r=tap rt=No ta=1 db=1621/11;round-gm-p:line=3.33 total=21/2 saved=10 db=1631/22;varwriteback-gm-p:r=wbp/11 db=1641/12;evaluate-gm-p:r=7/evp/12/3 ok=No db=1651/13;recref-gm-p:open=v1 set=rrp db=1661/11;transfer-gm-p:r=1/u1/20 db=1671/21;clearinit-gm-p:clear=0//[] init=1//0 db=1681/1;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1612/11;assigntemp-gm-b:r=tab rt=No ta=1 db=1622/11;round-gm-b:line=3.33 total=21/2 saved=10 db=1632/22;varwriteback-gm-b:r=wbb/11 db=1642/12;evaluate-gm-b:r=7/evb/12/3 ok=No db=1652/13;recref-gm-b:open=v1 set=rrb db=1662/11;transfer-gm-b:r=1/u1/20 db=1672/21;clearinit-gm-b:clear=0//[] init=1//0 db=1682/1;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1613/11;assigntemp-gm-a:r=taa rt=No ta=1 db=1623/11;round-gm-a:line=3.33 total=21/2 saved=10 db=1633/22;varwriteback-gm-a:r=wba/11 db=1643/12;evaluate-gm-a:r=7/eva/12/3 ok=No db=1653/13;recref-gm-a:open=v1 set=rra db=1663/11;transfer-gm-a:r=1/u1/20 db=1673/21;clearinit-gm-a:clear=0//[] init=1//0 db=1683/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalMarker_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-gm-p,x-assigntemp-gm-p,x-round-gm-p,x-varwriteback-gm-p,x-evaluate-gm-p,x-recref-gm-p,x-transfer-gm-p,x-clearinit-gm-p,mf,x-assign-gm-b,x-assigntemp-gm-b,x-round-gm-b,x-varwriteback-gm-b,x-evaluate-gm-b,x-recref-gm-b,x-transfer-gm-b,x-clearinit-gm-b,mf,x-assign-gm-a,x-assigntemp-gm-a,x-round-gm-a,x-varwriteback-gm-a,x-evaluate-gm-a,x-recref-gm-a,x-transfer-gm-a,x-clearinit-gm-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1611/11;assigntemp-gm-p:r=tap rt=No ta=1 db=1621/11;round-gm-p:line=3.33 total=21/2 saved=10 db=1631/22;varwriteback-gm-p:r=wbp/11 db=1641/12;evaluate-gm-p:r=7/evp/12/3 ok=No db=1651/13;recref-gm-p:open=v1 set=rrp db=1661/11;transfer-gm-p:r=1/u1/20 db=1671/21;clearinit-gm-p:clear=0//[] init=1//0 db=1681/1;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1612/11;assigntemp-gm-b:r=tab rt=No ta=1 db=1622/11;round-gm-b:line=3.33 total=21/2 saved=10 db=1632/22;varwriteback-gm-b:r=wbb/11 db=1642/12;evaluate-gm-b:r=7/evb/12/3 ok=No db=1652/13;recref-gm-b:open=v1 set=rrb db=1662/11;transfer-gm-b:r=1/u1/20 db=1672/21;clearinit-gm-b:clear=0//[] init=1//0 db=1682/1;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1613/11;assigntemp-gm-a:r=taa rt=No ta=1 db=1623/11;round-gm-a:line=3.33 total=21/2 saved=10 db=1633/22;varwriteback-gm-a:r=wba/11 db=1643/12;evaluate-gm-a:r=7/eva/12/3 ok=No db=1653/13;recref-gm-a:open=v1 set=rra db=1663/11;transfer-gm-a:r=1/u1/20 db=1673/21;clearinit-gm-a:clear=0//[] init=1//0 db=1683/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalMarker_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-gm-p,x-assigntemp-gm-p,x-round-gm-p,x-varwriteback-gm-p,x-evaluate-gm-p,x-recref-gm-p,x-transfer-gm-p,x-clearinit-gm-p,mf,x-assign-gm-b,x-assigntemp-gm-b,x-round-gm-b,x-varwriteback-gm-b,x-evaluate-gm-b,x-recref-gm-b,x-transfer-gm-b,x-clearinit-gm-b,ml,x-assign-gm-a,x-assigntemp-gm-a,x-round-gm-a,x-varwriteback-gm-a,x-evaluate-gm-a,x-recref-gm-a,x-transfer-gm-a,x-clearinit-gm-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=25 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1611/11;assigntemp-gm-p:r=tap rt=No ta=1 db=1621/11;round-gm-p:line=3.33 total=21/2 saved=10 db=1631/22;varwriteback-gm-p:r=wbp/11 db=1641/12;evaluate-gm-p:r=7/evp/12/3 ok=No db=1651/13;recref-gm-p:open=v1 set=rrp db=1661/11;transfer-gm-p:r=1/u1/20 db=1671/21;clearinit-gm-p:clear=0//[] init=1//0 db=1681/1;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1612/11;assigntemp-gm-b:r=tab rt=No ta=1 db=1622/11;round-gm-b:line=3.33 total=21/2 saved=10 db=1632/22;varwriteback-gm-b:r=wbb/11 db=1642/12;evaluate-gm-b:r=7/evb/12/3 ok=No db=1652/13;recref-gm-b:open=v1 set=rrb db=1662/11;transfer-gm-b:r=1/u1/20 db=1672/21;clearinit-gm-b:clear=0//[] init=1//0 db=1682/1;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1613/11;assigntemp-gm-a:r=taa rt=No ta=1 db=1623/11;round-gm-a:line=3.33 total=21/2 saved=10 db=1633/22;varwriteback-gm-a:r=wba/11 db=1643/12;evaluate-gm-a:r=7/eva/12/3 ok=No db=1653/13;recref-gm-a:open=v1 set=rra db=1663/11;transfer-gm-a:r=1/u1/20 db=1673/21;clearinit-gm-a:clear=0//[] init=1//0 db=1683/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalV_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-gv-p,w-assigntemp-gv-p,w-round-gv-p,w-varwriteback-gv-p,w-evaluate-gv-p,w-recref-gv-p,w-transfer-gv-p,w-clearinit-gv-p,mf,w-assign-gv-b,w-assigntemp-gv-b,w-round-gv-b,w-varwriteback-gv-b,w-evaluate-gv-b,w-recref-gv-b,w-transfer-gv-b,w-clearinit-gv-b,mf,w-assign-gv-a,w-assigntemp-gv-a,w-round-gv-a,w-varwriteback-gv-a,w-evaluate-gv-a,w-recref-gv-a,w-transfer-gv-a,w-clearinit-gv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gv-p:r=tap rt=No ta=1;round-gv-p:line=3.33 total=20/2 saved=10;varwriteback-gv-p:r=wbp/11;evaluate-gv-p:r=7/evp/12/3 ok=No;recref-gv-p:open=v1 set=rrp;transfer-gv-p:r=1/u1/20;clearinit-gv-p:clear=0//[] init=1//0;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gv-b:r=tab rt=No ta=1;round-gv-b:line=3.33 total=20/2 saved=10;varwriteback-gv-b:r=wbb/11;evaluate-gv-b:r=7/evb/12/3 ok=No;recref-gv-b:open=v1 set=rrb;transfer-gv-b:r=1/u1/20;clearinit-gv-b:clear=0//[] init=1//0;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gv-a:r=taa rt=No ta=1;round-gv-a:line=3.33 total=20/2 saved=10;varwriteback-gv-a:r=wba/11;evaluate-gv-a:r=7/eva/12/3 ok=No;recref-gv-a:open=v1 set=rra;transfer-gv-a:r=1/u1/20;clearinit-gv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalV_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-gv-p,w-assigntemp-gv-p,w-round-gv-p,w-varwriteback-gv-p,w-evaluate-gv-p,w-recref-gv-p,w-transfer-gv-p,w-clearinit-gv-p,mf,w-assign-gv-b,w-assigntemp-gv-b,w-round-gv-b,w-varwriteback-gv-b,w-evaluate-gv-b,w-recref-gv-b,w-transfer-gv-b,w-clearinit-gv-b,ml,w-assign-gv-a,w-assigntemp-gv-a,w-round-gv-a,w-varwriteback-gv-a,w-evaluate-gv-a,w-recref-gv-a,w-transfer-gv-a,w-clearinit-gv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gv-p:r=tap rt=No ta=1;round-gv-p:line=3.33 total=20/2 saved=10;varwriteback-gv-p:r=wbp/11;evaluate-gv-p:r=7/evp/12/3 ok=No;recref-gv-p:open=v1 set=rrp;transfer-gv-p:r=1/u1/20;clearinit-gv-p:clear=0//[] init=1//0;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gv-b:r=tab rt=No ta=1;round-gv-b:line=3.33 total=20/2 saved=10;varwriteback-gv-b:r=wbb/11;evaluate-gv-b:r=7/evb/12/3 ok=No;recref-gv-b:open=v1 set=rrb;transfer-gv-b:r=1/u1/20;clearinit-gv-b:clear=0//[] init=1//0;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gv-a:r=taa rt=No ta=1;round-gv-a:line=3.33 total=20/2 saved=10;varwriteback-gv-a:r=wba/11;evaluate-gv-a:r=7/eva/12/3 ok=No;recref-gv-a:open=v1 set=rra;transfer-gv-a:r=1/u1/20;clearinit-gv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalV_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-gv-p,w-assigntemp-gv-p,w-round-gv-p,w-varwriteback-gv-p,w-evaluate-gv-p,w-recref-gv-p,w-transfer-gv-p,w-clearinit-gv-p,mf,w-assign-gv-b,w-assigntemp-gv-b,w-round-gv-b,w-varwriteback-gv-b,w-evaluate-gv-b,w-recref-gv-b,w-transfer-gv-b,w-clearinit-gv-b,mf,w-assign-gv-a,w-assigntemp-gv-a,w-round-gv-a,w-varwriteback-gv-a,w-evaluate-gv-a,w-recref-gv-a,w-transfer-gv-a,w-clearinit-gv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gv-p:r=tap rt=No ta=1;round-gv-p:line=3.33 total=20/2 saved=10;varwriteback-gv-p:r=wbp/11;evaluate-gv-p:r=7/evp/12/3 ok=No;recref-gv-p:open=v1 set=rrp;transfer-gv-p:r=1/u1/20;clearinit-gv-p:clear=0//[] init=1//0;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gv-b:r=tab rt=No ta=1;round-gv-b:line=3.33 total=20/2 saved=10;varwriteback-gv-b:r=wbb/11;evaluate-gv-b:r=7/evb/12/3 ok=No;recref-gv-b:open=v1 set=rrb;transfer-gv-b:r=1/u1/20;clearinit-gv-b:clear=0//[] init=1//0;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gv-a:r=taa rt=No ta=1;round-gv-a:line=3.33 total=20/2 saved=10;varwriteback-gv-a:r=wba/11;evaluate-gv-a:r=7/eva/12/3 ok=No;recref-gv-a:open=v1 set=rra;transfer-gv-a:r=1/u1/20;clearinit-gv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalV_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-gv-p,w-assigntemp-gv-p,w-round-gv-p,w-varwriteback-gv-p,w-evaluate-gv-p,w-recref-gv-p,w-transfer-gv-p,w-clearinit-gv-p,mf,w-assign-gv-b,w-assigntemp-gv-b,w-round-gv-b,w-varwriteback-gv-b,w-evaluate-gv-b,w-recref-gv-b,w-transfer-gv-b,w-clearinit-gv-b,ml,w-assign-gv-a,w-assigntemp-gv-a,w-round-gv-a,w-varwriteback-gv-a,w-evaluate-gv-a,w-recref-gv-a,w-transfer-gv-a,w-clearinit-gv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gv-p:r=tap rt=No ta=1;round-gv-p:line=3.33 total=20/2 saved=10;varwriteback-gv-p:r=wbp/11;evaluate-gv-p:r=7/evp/12/3 ok=No;recref-gv-p:open=v1 set=rrp;transfer-gv-p:r=1/u1/20;clearinit-gv-p:clear=0//[] init=1//0;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gv-b:r=tab rt=No ta=1;round-gv-b:line=3.33 total=20/2 saved=10;varwriteback-gv-b:r=wbb/11;evaluate-gv-b:r=7/evb/12/3 ok=No;recref-gv-b:open=v1 set=rrb;transfer-gv-b:r=1/u1/20;clearinit-gv-b:clear=0//[] init=1//0;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gv-a:r=taa rt=No ta=1;round-gv-a:line=3.33 total=20/2 saved=10;varwriteback-gv-a:r=wba/11;evaluate-gv-a:r=7/eva/12/3 ok=No;recref-gv-a:open=v1 set=rra;transfer-gv-a:r=1/u1/20;clearinit-gv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalV_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-gv-p,x-assigntemp-gv-p,x-round-gv-p,x-varwriteback-gv-p,x-evaluate-gv-p,x-recref-gv-p,x-transfer-gv-p,x-clearinit-gv-p,mf,x-assign-gv-b,x-assigntemp-gv-b,x-round-gv-b,x-varwriteback-gv-b,x-evaluate-gv-b,x-recref-gv-b,x-transfer-gv-b,x-clearinit-gv-b,mf,x-assign-gv-a,x-assigntemp-gv-a,x-round-gv-a,x-varwriteback-gv-a,x-evaluate-gv-a,x-recref-gv-a,x-transfer-gv-a,x-clearinit-gv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1711/11;assigntemp-gv-p:r=tap rt=No ta=1 db=1721/11;round-gv-p:line=3.33 total=21/2 saved=10 db=1731/22;varwriteback-gv-p:r=wbp/11 db=1741/12;evaluate-gv-p:r=7/evp/12/3 ok=No db=1751/13;recref-gv-p:open=v1 set=rrp db=1761/11;transfer-gv-p:r=1/u1/20 db=1771/21;clearinit-gv-p:clear=0//[] init=1//0 db=1781/1;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1712/11;assigntemp-gv-b:r=tab rt=No ta=1 db=1722/11;round-gv-b:line=3.33 total=21/2 saved=10 db=1732/22;varwriteback-gv-b:r=wbb/11 db=1742/12;evaluate-gv-b:r=7/evb/12/3 ok=No db=1752/13;recref-gv-b:open=v1 set=rrb db=1762/11;transfer-gv-b:r=1/u1/20 db=1772/21;clearinit-gv-b:clear=0//[] init=1//0 db=1782/1;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1713/11;assigntemp-gv-a:r=taa rt=No ta=1 db=1723/11;round-gv-a:line=3.33 total=21/2 saved=10 db=1733/22;varwriteback-gv-a:r=wba/11 db=1743/12;evaluate-gv-a:r=7/eva/12/3 ok=No db=1753/13;recref-gv-a:open=v1 set=rra db=1763/11;transfer-gv-a:r=1/u1/20 db=1773/21;clearinit-gv-a:clear=0//[] init=1//0 db=1783/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalV_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-gv-p,x-assigntemp-gv-p,x-round-gv-p,x-varwriteback-gv-p,x-evaluate-gv-p,x-recref-gv-p,x-transfer-gv-p,x-clearinit-gv-p,mf,x-assign-gv-b,x-assigntemp-gv-b,x-round-gv-b,x-varwriteback-gv-b,x-evaluate-gv-b,x-recref-gv-b,x-transfer-gv-b,x-clearinit-gv-b,ml,x-assign-gv-a,x-assigntemp-gv-a,x-round-gv-a,x-varwriteback-gv-a,x-evaluate-gv-a,x-recref-gv-a,x-transfer-gv-a,x-clearinit-gv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1711/11;assigntemp-gv-p:r=tap rt=No ta=1 db=1721/11;round-gv-p:line=3.33 total=21/2 saved=10 db=1731/22;varwriteback-gv-p:r=wbp/11 db=1741/12;evaluate-gv-p:r=7/evp/12/3 ok=No db=1751/13;recref-gv-p:open=v1 set=rrp db=1761/11;transfer-gv-p:r=1/u1/20 db=1771/21;clearinit-gv-p:clear=0//[] init=1//0 db=1781/1;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1712/11;assigntemp-gv-b:r=tab rt=No ta=1 db=1722/11;round-gv-b:line=3.33 total=21/2 saved=10 db=1732/22;varwriteback-gv-b:r=wbb/11 db=1742/12;evaluate-gv-b:r=7/evb/12/3 ok=No db=1752/13;recref-gv-b:open=v1 set=rrb db=1762/11;transfer-gv-b:r=1/u1/20 db=1772/21;clearinit-gv-b:clear=0//[] init=1//0 db=1782/1;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1713/11;assigntemp-gv-a:r=taa rt=No ta=1 db=1723/11;round-gv-a:line=3.33 total=21/2 saved=10 db=1733/22;varwriteback-gv-a:r=wba/11 db=1743/12;evaluate-gv-a:r=7/eva/12/3 ok=No db=1753/13;recref-gv-a:open=v1 set=rra db=1763/11;transfer-gv-a:r=1/u1/20 db=1773/21;clearinit-gv-a:clear=0//[] init=1//0 db=1783/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalV_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-gv-p,x-assigntemp-gv-p,x-round-gv-p,x-varwriteback-gv-p,x-evaluate-gv-p,x-recref-gv-p,x-transfer-gv-p,x-clearinit-gv-p,mf,x-assign-gv-b,x-assigntemp-gv-b,x-round-gv-b,x-varwriteback-gv-b,x-evaluate-gv-b,x-recref-gv-b,x-transfer-gv-b,x-clearinit-gv-b,mf,x-assign-gv-a,x-assigntemp-gv-a,x-round-gv-a,x-varwriteback-gv-a,x-evaluate-gv-a,x-recref-gv-a,x-transfer-gv-a,x-clearinit-gv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1711/11;assigntemp-gv-p:r=tap rt=No ta=1 db=1721/11;round-gv-p:line=3.33 total=21/2 saved=10 db=1731/22;varwriteback-gv-p:r=wbp/11 db=1741/12;evaluate-gv-p:r=7/evp/12/3 ok=No db=1751/13;recref-gv-p:open=v1 set=rrp db=1761/11;transfer-gv-p:r=1/u1/20 db=1771/21;clearinit-gv-p:clear=0//[] init=1//0 db=1781/1;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1712/11;assigntemp-gv-b:r=tab rt=No ta=1 db=1722/11;round-gv-b:line=3.33 total=21/2 saved=10 db=1732/22;varwriteback-gv-b:r=wbb/11 db=1742/12;evaluate-gv-b:r=7/evb/12/3 ok=No db=1752/13;recref-gv-b:open=v1 set=rrb db=1762/11;transfer-gv-b:r=1/u1/20 db=1772/21;clearinit-gv-b:clear=0//[] init=1//0 db=1782/1;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1713/11;assigntemp-gv-a:r=taa rt=No ta=1 db=1723/11;round-gv-a:line=3.33 total=21/2 saved=10 db=1733/22;varwriteback-gv-a:r=wba/11 db=1743/12;evaluate-gv-a:r=7/eva/12/3 ok=No db=1753/13;recref-gv-a:open=v1 set=rra db=1763/11;transfer-gv-a:r=1/u1/20 db=1773/21;clearinit-gv-a:clear=0//[] init=1//0 db=1783/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalV_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-gv-p,x-assigntemp-gv-p,x-round-gv-p,x-varwriteback-gv-p,x-evaluate-gv-p,x-recref-gv-p,x-transfer-gv-p,x-clearinit-gv-p,mf,x-assign-gv-b,x-assigntemp-gv-b,x-round-gv-b,x-varwriteback-gv-b,x-evaluate-gv-b,x-recref-gv-b,x-transfer-gv-b,x-clearinit-gv-b,ml,x-assign-gv-a,x-assigntemp-gv-a,x-round-gv-a,x-varwriteback-gv-a,x-evaluate-gv-a,x-recref-gv-a,x-transfer-gv-a,x-clearinit-gv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=25 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1711/11;assigntemp-gv-p:r=tap rt=No ta=1 db=1721/11;round-gv-p:line=3.33 total=21/2 saved=10 db=1731/22;varwriteback-gv-p:r=wbp/11 db=1741/12;evaluate-gv-p:r=7/evp/12/3 ok=No db=1751/13;recref-gv-p:open=v1 set=rrp db=1761/11;transfer-gv-p:r=1/u1/20 db=1771/21;clearinit-gv-p:clear=0//[] init=1//0 db=1781/1;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1712/11;assigntemp-gv-b:r=tab rt=No ta=1 db=1722/11;round-gv-b:line=3.33 total=21/2 saved=10 db=1732/22;varwriteback-gv-b:r=wbb/11 db=1742/12;evaluate-gv-b:r=7/evb/12/3 ok=No db=1752/13;recref-gv-b:open=v1 set=rrb db=1762/11;transfer-gv-b:r=1/u1/20 db=1772/21;clearinit-gv-b:clear=0//[] init=1//0 db=1782/1;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1713/11;assigntemp-gv-a:r=taa rt=No ta=1 db=1723/11;round-gv-a:line=3.33 total=21/2 saved=10 db=1733/22;varwriteback-gv-a:r=wba/11 db=1743/12;evaluate-gv-a:r=7/eva/12/3 ok=No db=1753/13;recref-gv-a:open=v1 set=rra db=1763/11;transfer-gv-a:r=1/u1/20 db=1773/21;clearinit-gv-a:clear=0//[] init=1//0 db=1783/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalU_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-gu-p,w-assigntemp-gu-p,w-round-gu-p,w-varwriteback-gu-p,w-evaluate-gu-p,w-recref-gu-p,w-transfer-gu-p,w-clearinit-gu-p,mf,w-assign-gu-b,w-assigntemp-gu-b,w-round-gu-b,w-varwriteback-gu-b,w-evaluate-gu-b,w-recref-gu-b,w-transfer-gu-b,w-clearinit-gu-b,mf,w-assign-gu-a,w-assigntemp-gu-a,w-round-gu-a,w-varwriteback-gu-a,w-evaluate-gu-a,w-recref-gu-a,w-transfer-gu-a,w-clearinit-gu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gu-p:r=tap rt=No ta=1;round-gu-p:line=6.67 total=40/2 saved=20;varwriteback-gu-p:r=wbp/21;evaluate-gu-p:r=7/evp/12/3 ok=No;recref-gu-p:open=u1 set=rrp;transfer-gu-p:r=1/v1/10;clearinit-gu-p:clear=0//[] init=1//0;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gu-b:r=tab rt=No ta=1;round-gu-b:line=6.67 total=40/2 saved=20;varwriteback-gu-b:r=wbb/21;evaluate-gu-b:r=7/evb/12/3 ok=No;recref-gu-b:open=u1 set=rrb;transfer-gu-b:r=1/v1/10;clearinit-gu-b:clear=0//[] init=1//0;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gu-a:r=taa rt=No ta=1;round-gu-a:line=6.67 total=40/2 saved=20;varwriteback-gu-a:r=wba/21;evaluate-gu-a:r=7/eva/12/3 ok=No;recref-gu-a:open=u1 set=rra;transfer-gu-a:r=1/v1/10;clearinit-gu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalU_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-gu-p,w-assigntemp-gu-p,w-round-gu-p,w-varwriteback-gu-p,w-evaluate-gu-p,w-recref-gu-p,w-transfer-gu-p,w-clearinit-gu-p,mf,w-assign-gu-b,w-assigntemp-gu-b,w-round-gu-b,w-varwriteback-gu-b,w-evaluate-gu-b,w-recref-gu-b,w-transfer-gu-b,w-clearinit-gu-b,ml,w-assign-gu-a,w-assigntemp-gu-a,w-round-gu-a,w-varwriteback-gu-a,w-evaluate-gu-a,w-recref-gu-a,w-transfer-gu-a,w-clearinit-gu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gu-p:r=tap rt=No ta=1;round-gu-p:line=6.67 total=40/2 saved=20;varwriteback-gu-p:r=wbp/21;evaluate-gu-p:r=7/evp/12/3 ok=No;recref-gu-p:open=u1 set=rrp;transfer-gu-p:r=1/v1/10;clearinit-gu-p:clear=0//[] init=1//0;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gu-b:r=tab rt=No ta=1;round-gu-b:line=6.67 total=40/2 saved=20;varwriteback-gu-b:r=wbb/21;evaluate-gu-b:r=7/evb/12/3 ok=No;recref-gu-b:open=u1 set=rrb;transfer-gu-b:r=1/v1/10;clearinit-gu-b:clear=0//[] init=1//0;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gu-a:r=taa rt=No ta=1;round-gu-a:line=6.67 total=40/2 saved=20;varwriteback-gu-a:r=wba/21;evaluate-gu-a:r=7/eva/12/3 ok=No;recref-gu-a:open=u1 set=rra;transfer-gu-a:r=1/v1/10;clearinit-gu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalU_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-gu-p,w-assigntemp-gu-p,w-round-gu-p,w-varwriteback-gu-p,w-evaluate-gu-p,w-recref-gu-p,w-transfer-gu-p,w-clearinit-gu-p,mf,w-assign-gu-b,w-assigntemp-gu-b,w-round-gu-b,w-varwriteback-gu-b,w-evaluate-gu-b,w-recref-gu-b,w-transfer-gu-b,w-clearinit-gu-b,mf,w-assign-gu-a,w-assigntemp-gu-a,w-round-gu-a,w-varwriteback-gu-a,w-evaluate-gu-a,w-recref-gu-a,w-transfer-gu-a,w-clearinit-gu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gu-p:r=tap rt=No ta=1;round-gu-p:line=6.67 total=40/2 saved=20;varwriteback-gu-p:r=wbp/21;evaluate-gu-p:r=7/evp/12/3 ok=No;recref-gu-p:open=u1 set=rrp;transfer-gu-p:r=1/v1/10;clearinit-gu-p:clear=0//[] init=1//0;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gu-b:r=tab rt=No ta=1;round-gu-b:line=6.67 total=40/2 saved=20;varwriteback-gu-b:r=wbb/21;evaluate-gu-b:r=7/evb/12/3 ok=No;recref-gu-b:open=u1 set=rrb;transfer-gu-b:r=1/v1/10;clearinit-gu-b:clear=0//[] init=1//0;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gu-a:r=taa rt=No ta=1;round-gu-a:line=6.67 total=40/2 saved=20;varwriteback-gu-a:r=wba/21;evaluate-gu-a:r=7/eva/12/3 ok=No;recref-gu-a:open=u1 set=rra;transfer-gu-a:r=1/v1/10;clearinit-gu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalU_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-gu-p,w-assigntemp-gu-p,w-round-gu-p,w-varwriteback-gu-p,w-evaluate-gu-p,w-recref-gu-p,w-transfer-gu-p,w-clearinit-gu-p,mf,w-assign-gu-b,w-assigntemp-gu-b,w-round-gu-b,w-varwriteback-gu-b,w-evaluate-gu-b,w-recref-gu-b,w-transfer-gu-b,w-clearinit-gu-b,ml,w-assign-gu-a,w-assigntemp-gu-a,w-round-gu-a,w-varwriteback-gu-a,w-evaluate-gu-a,w-recref-gu-a,w-transfer-gu-a,w-clearinit-gu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gu-p:r=tap rt=No ta=1;round-gu-p:line=6.67 total=40/2 saved=20;varwriteback-gu-p:r=wbp/21;evaluate-gu-p:r=7/evp/12/3 ok=No;recref-gu-p:open=u1 set=rrp;transfer-gu-p:r=1/v1/10;clearinit-gu-p:clear=0//[] init=1//0;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gu-b:r=tab rt=No ta=1;round-gu-b:line=6.67 total=40/2 saved=20;varwriteback-gu-b:r=wbb/21;evaluate-gu-b:r=7/evb/12/3 ok=No;recref-gu-b:open=u1 set=rrb;transfer-gu-b:r=1/v1/10;clearinit-gu-b:clear=0//[] init=1//0;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gu-a:r=taa rt=No ta=1;round-gu-a:line=6.67 total=40/2 saved=20;varwriteback-gu-a:r=wba/21;evaluate-gu-a:r=7/eva/12/3 ok=No;recref-gu-a:open=u1 set=rra;transfer-gu-a:r=1/v1/10;clearinit-gu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalU_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-gu-p,x-assigntemp-gu-p,x-round-gu-p,x-varwriteback-gu-p,x-evaluate-gu-p,x-recref-gu-p,x-transfer-gu-p,x-clearinit-gu-p,mf,x-assign-gu-b,x-assigntemp-gu-b,x-round-gu-b,x-varwriteback-gu-b,x-evaluate-gu-b,x-recref-gu-b,x-transfer-gu-b,x-clearinit-gu-b,mf,x-assign-gu-a,x-assigntemp-gu-a,x-round-gu-a,x-varwriteback-gu-a,x-evaluate-gu-a,x-recref-gu-a,x-transfer-gu-a,x-clearinit-gu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1811/21;assigntemp-gu-p:r=tap rt=No ta=1 db=1821/21;round-gu-p:line=6.67 total=41/2 saved=20 db=1831/42;varwriteback-gu-p:r=wbp/21 db=1841/22;evaluate-gu-p:r=7/evp/12/3 ok=No db=1851/13;recref-gu-p:open=u1 set=rrp db=1861/21;transfer-gu-p:r=1/v1/10 db=1871/11;clearinit-gu-p:clear=0//[] init=1//0 db=1881/1;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1812/21;assigntemp-gu-b:r=tab rt=No ta=1 db=1822/21;round-gu-b:line=6.67 total=41/2 saved=20 db=1832/42;varwriteback-gu-b:r=wbb/21 db=1842/22;evaluate-gu-b:r=7/evb/12/3 ok=No db=1852/13;recref-gu-b:open=u1 set=rrb db=1862/21;transfer-gu-b:r=1/v1/10 db=1872/11;clearinit-gu-b:clear=0//[] init=1//0 db=1882/1;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1813/21;assigntemp-gu-a:r=taa rt=No ta=1 db=1823/21;round-gu-a:line=6.67 total=41/2 saved=20 db=1833/42;varwriteback-gu-a:r=wba/21 db=1843/22;evaluate-gu-a:r=7/eva/12/3 ok=No db=1853/13;recref-gu-a:open=u1 set=rra db=1863/21;transfer-gu-a:r=1/v1/10 db=1873/11;clearinit-gu-a:clear=0//[] init=1//0 db=1883/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalU_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-gu-p,x-assigntemp-gu-p,x-round-gu-p,x-varwriteback-gu-p,x-evaluate-gu-p,x-recref-gu-p,x-transfer-gu-p,x-clearinit-gu-p,mf,x-assign-gu-b,x-assigntemp-gu-b,x-round-gu-b,x-varwriteback-gu-b,x-evaluate-gu-b,x-recref-gu-b,x-transfer-gu-b,x-clearinit-gu-b,ml,x-assign-gu-a,x-assigntemp-gu-a,x-round-gu-a,x-varwriteback-gu-a,x-evaluate-gu-a,x-recref-gu-a,x-transfer-gu-a,x-clearinit-gu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1811/21;assigntemp-gu-p:r=tap rt=No ta=1 db=1821/21;round-gu-p:line=6.67 total=41/2 saved=20 db=1831/42;varwriteback-gu-p:r=wbp/21 db=1841/22;evaluate-gu-p:r=7/evp/12/3 ok=No db=1851/13;recref-gu-p:open=u1 set=rrp db=1861/21;transfer-gu-p:r=1/v1/10 db=1871/11;clearinit-gu-p:clear=0//[] init=1//0 db=1881/1;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1812/21;assigntemp-gu-b:r=tab rt=No ta=1 db=1822/21;round-gu-b:line=6.67 total=41/2 saved=20 db=1832/42;varwriteback-gu-b:r=wbb/21 db=1842/22;evaluate-gu-b:r=7/evb/12/3 ok=No db=1852/13;recref-gu-b:open=u1 set=rrb db=1862/21;transfer-gu-b:r=1/v1/10 db=1872/11;clearinit-gu-b:clear=0//[] init=1//0 db=1882/1;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1813/21;assigntemp-gu-a:r=taa rt=No ta=1 db=1823/21;round-gu-a:line=6.67 total=41/2 saved=20 db=1833/42;varwriteback-gu-a:r=wba/21 db=1843/22;evaluate-gu-a:r=7/eva/12/3 ok=No db=1853/13;recref-gu-a:open=u1 set=rra db=1863/21;transfer-gu-a:r=1/v1/10 db=1873/11;clearinit-gu-a:clear=0//[] init=1//0 db=1883/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalU_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-gu-p,x-assigntemp-gu-p,x-round-gu-p,x-varwriteback-gu-p,x-evaluate-gu-p,x-recref-gu-p,x-transfer-gu-p,x-clearinit-gu-p,mf,x-assign-gu-b,x-assigntemp-gu-b,x-round-gu-b,x-varwriteback-gu-b,x-evaluate-gu-b,x-recref-gu-b,x-transfer-gu-b,x-clearinit-gu-b,mf,x-assign-gu-a,x-assigntemp-gu-a,x-round-gu-a,x-varwriteback-gu-a,x-evaluate-gu-a,x-recref-gu-a,x-transfer-gu-a,x-clearinit-gu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1811/21;assigntemp-gu-p:r=tap rt=No ta=1 db=1821/21;round-gu-p:line=6.67 total=41/2 saved=20 db=1831/42;varwriteback-gu-p:r=wbp/21 db=1841/22;evaluate-gu-p:r=7/evp/12/3 ok=No db=1851/13;recref-gu-p:open=u1 set=rrp db=1861/21;transfer-gu-p:r=1/v1/10 db=1871/11;clearinit-gu-p:clear=0//[] init=1//0 db=1881/1;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1812/21;assigntemp-gu-b:r=tab rt=No ta=1 db=1822/21;round-gu-b:line=6.67 total=41/2 saved=20 db=1832/42;varwriteback-gu-b:r=wbb/21 db=1842/22;evaluate-gu-b:r=7/evb/12/3 ok=No db=1852/13;recref-gu-b:open=u1 set=rrb db=1862/21;transfer-gu-b:r=1/v1/10 db=1872/11;clearinit-gu-b:clear=0//[] init=1//0 db=1882/1;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1813/21;assigntemp-gu-a:r=taa rt=No ta=1 db=1823/21;round-gu-a:line=6.67 total=41/2 saved=20 db=1833/42;varwriteback-gu-a:r=wba/21 db=1843/22;evaluate-gu-a:r=7/eva/12/3 ok=No db=1853/13;recref-gu-a:open=u1 set=rra db=1863/21;transfer-gu-a:r=1/v1/10 db=1873/11;clearinit-gu-a:clear=0//[] init=1//0 db=1883/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_GlobalU_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-gu-p,x-assigntemp-gu-p,x-round-gu-p,x-varwriteback-gu-p,x-evaluate-gu-p,x-recref-gu-p,x-transfer-gu-p,x-clearinit-gu-p,mf,x-assign-gu-b,x-assigntemp-gu-b,x-round-gu-b,x-varwriteback-gu-b,x-evaluate-gu-b,x-recref-gu-b,x-transfer-gu-b,x-clearinit-gu-b,ml,x-assign-gu-a,x-assigntemp-gu-a,x-round-gu-a,x-varwriteback-gu-a,x-evaluate-gu-a,x-recref-gu-a,x-transfer-gu-a,x-clearinit-gu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=25;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1811/21;assigntemp-gu-p:r=tap rt=No ta=1 db=1821/21;round-gu-p:line=6.67 total=41/2 saved=20 db=1831/42;varwriteback-gu-p:r=wbp/21 db=1841/22;evaluate-gu-p:r=7/evp/12/3 ok=No db=1851/13;recref-gu-p:open=u1 set=rrp db=1861/21;transfer-gu-p:r=1/v1/10 db=1871/11;clearinit-gu-p:clear=0//[] init=1//0 db=1881/1;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1812/21;assigntemp-gu-b:r=tab rt=No ta=1 db=1822/21;round-gu-b:line=6.67 total=41/2 saved=20 db=1832/42;varwriteback-gu-b:r=wbb/21 db=1842/22;evaluate-gu-b:r=7/evb/12/3 ok=No db=1852/13;recref-gu-b:open=u1 set=rrb db=1862/21;transfer-gu-b:r=1/v1/10 db=1872/11;clearinit-gu-b:clear=0//[] init=1//0 db=1882/1;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1813/21;assigntemp-gu-a:r=taa rt=No ta=1 db=1823/21;round-gu-a:line=6.67 total=41/2 saved=20 db=1833/42;varwriteback-gu-a:r=wba/21 db=1843/22;evaluate-gu-a:r=7/eva/12/3 ok=No db=1853/13;recref-gu-a:open=u1 set=rra db=1863/21;transfer-gu-a:r=1/v1/10 db=1873/11;clearinit-gu-a:clear=0//[] init=1//0 db=1883/1;');
        Observer.Expect('caller rows', 'after v=1 u=25');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=25 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalV_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-iv-p,w-assigntemp-iv-p,w-round-iv-p,w-varwriteback-iv-p,w-evaluate-iv-p,w-recref-iv-p,w-transfer-iv-p,w-clearinit-iv-p,mf,w-assign-iv-b,w-assigntemp-iv-b,w-round-iv-b,w-varwriteback-iv-b,w-evaluate-iv-b,w-recref-iv-b,w-transfer-iv-b,w-clearinit-iv-b,mf,w-assign-iv-a,w-assigntemp-iv-a,w-round-iv-a,w-varwriteback-iv-a,w-evaluate-iv-a,w-recref-iv-a,w-transfer-iv-a,w-clearinit-iv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iv-p:r=tap rt=No ta=1;round-iv-p:line=3.33 total=20/2 saved=10;varwriteback-iv-p:r=wbp/11;evaluate-iv-p:r=7/evp/12/3 ok=No;recref-iv-p:open=v1 set=rrp;transfer-iv-p:r=1/u1/20;clearinit-iv-p:clear=0//[] init=1//0;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iv-b:r=tab rt=No ta=1;round-iv-b:line=3.33 total=20/2 saved=10;varwriteback-iv-b:r=wbb/11;evaluate-iv-b:r=7/evb/12/3 ok=No;recref-iv-b:open=v1 set=rrb;transfer-iv-b:r=1/u1/20;clearinit-iv-b:clear=0//[] init=1//0;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iv-a:r=taa rt=No ta=1;round-iv-a:line=3.33 total=20/2 saved=10;varwriteback-iv-a:r=wba/11;evaluate-iv-a:r=7/eva/12/3 ok=No;recref-iv-a:open=v1 set=rra;transfer-iv-a:r=1/u1/20;clearinit-iv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalV_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-iv-p,w-assigntemp-iv-p,w-round-iv-p,w-varwriteback-iv-p,w-evaluate-iv-p,w-recref-iv-p,w-transfer-iv-p,w-clearinit-iv-p,mf,w-assign-iv-b,w-assigntemp-iv-b,w-round-iv-b,w-varwriteback-iv-b,w-evaluate-iv-b,w-recref-iv-b,w-transfer-iv-b,w-clearinit-iv-b,ml,w-assign-iv-a,w-assigntemp-iv-a,w-round-iv-a,w-varwriteback-iv-a,w-evaluate-iv-a,w-recref-iv-a,w-transfer-iv-a,w-clearinit-iv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iv-p:r=tap rt=No ta=1;round-iv-p:line=3.33 total=20/2 saved=10;varwriteback-iv-p:r=wbp/11;evaluate-iv-p:r=7/evp/12/3 ok=No;recref-iv-p:open=v1 set=rrp;transfer-iv-p:r=1/u1/20;clearinit-iv-p:clear=0//[] init=1//0;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iv-b:r=tab rt=No ta=1;round-iv-b:line=3.33 total=20/2 saved=10;varwriteback-iv-b:r=wbb/11;evaluate-iv-b:r=7/evb/12/3 ok=No;recref-iv-b:open=v1 set=rrb;transfer-iv-b:r=1/u1/20;clearinit-iv-b:clear=0//[] init=1//0;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iv-a:r=taa rt=No ta=1;round-iv-a:line=3.33 total=20/2 saved=10;varwriteback-iv-a:r=wba/11;evaluate-iv-a:r=7/eva/12/3 ok=No;recref-iv-a:open=v1 set=rra;transfer-iv-a:r=1/u1/20;clearinit-iv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalV_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-iv-p,w-assigntemp-iv-p,w-round-iv-p,w-varwriteback-iv-p,w-evaluate-iv-p,w-recref-iv-p,w-transfer-iv-p,w-clearinit-iv-p,mf,w-assign-iv-b,w-assigntemp-iv-b,w-round-iv-b,w-varwriteback-iv-b,w-evaluate-iv-b,w-recref-iv-b,w-transfer-iv-b,w-clearinit-iv-b,mf,w-assign-iv-a,w-assigntemp-iv-a,w-round-iv-a,w-varwriteback-iv-a,w-evaluate-iv-a,w-recref-iv-a,w-transfer-iv-a,w-clearinit-iv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iv-p:r=tap rt=No ta=1;round-iv-p:line=3.33 total=20/2 saved=10;varwriteback-iv-p:r=wbp/11;evaluate-iv-p:r=7/evp/12/3 ok=No;recref-iv-p:open=v1 set=rrp;transfer-iv-p:r=1/u1/20;clearinit-iv-p:clear=0//[] init=1//0;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iv-b:r=tab rt=No ta=1;round-iv-b:line=3.33 total=20/2 saved=10;varwriteback-iv-b:r=wbb/11;evaluate-iv-b:r=7/evb/12/3 ok=No;recref-iv-b:open=v1 set=rrb;transfer-iv-b:r=1/u1/20;clearinit-iv-b:clear=0//[] init=1//0;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iv-a:r=taa rt=No ta=1;round-iv-a:line=3.33 total=20/2 saved=10;varwriteback-iv-a:r=wba/11;evaluate-iv-a:r=7/eva/12/3 ok=No;recref-iv-a:open=v1 set=rra;transfer-iv-a:r=1/u1/20;clearinit-iv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalV_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-iv-p,w-assigntemp-iv-p,w-round-iv-p,w-varwriteback-iv-p,w-evaluate-iv-p,w-recref-iv-p,w-transfer-iv-p,w-clearinit-iv-p,mf,w-assign-iv-b,w-assigntemp-iv-b,w-round-iv-b,w-varwriteback-iv-b,w-evaluate-iv-b,w-recref-iv-b,w-transfer-iv-b,w-clearinit-iv-b,ml,w-assign-iv-a,w-assigntemp-iv-a,w-round-iv-a,w-varwriteback-iv-a,w-evaluate-iv-a,w-recref-iv-a,w-transfer-iv-a,w-clearinit-iv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iv-p:r=tap rt=No ta=1;round-iv-p:line=3.33 total=20/2 saved=10;varwriteback-iv-p:r=wbp/11;evaluate-iv-p:r=7/evp/12/3 ok=No;recref-iv-p:open=v1 set=rrp;transfer-iv-p:r=1/u1/20;clearinit-iv-p:clear=0//[] init=1//0;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iv-b:r=tab rt=No ta=1;round-iv-b:line=3.33 total=20/2 saved=10;varwriteback-iv-b:r=wbb/11;evaluate-iv-b:r=7/evb/12/3 ok=No;recref-iv-b:open=v1 set=rrb;transfer-iv-b:r=1/u1/20;clearinit-iv-b:clear=0//[] init=1//0;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iv-a:r=taa rt=No ta=1;round-iv-a:line=3.33 total=20/2 saved=10;varwriteback-iv-a:r=wba/11;evaluate-iv-a:r=7/eva/12/3 ok=No;recref-iv-a:open=v1 set=rra;transfer-iv-a:r=1/u1/20;clearinit-iv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalV_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-iv-p,x-assigntemp-iv-p,x-round-iv-p,x-varwriteback-iv-p,x-evaluate-iv-p,x-recref-iv-p,x-transfer-iv-p,x-clearinit-iv-p,mf,x-assign-iv-b,x-assigntemp-iv-b,x-round-iv-b,x-varwriteback-iv-b,x-evaluate-iv-b,x-recref-iv-b,x-transfer-iv-b,x-clearinit-iv-b,mf,x-assign-iv-a,x-assigntemp-iv-a,x-round-iv-a,x-varwriteback-iv-a,x-evaluate-iv-a,x-recref-iv-a,x-transfer-iv-a,x-clearinit-iv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1911/11;assigntemp-iv-p:r=tap rt=No ta=1 db=1921/11;round-iv-p:line=3.33 total=21/2 saved=10 db=1931/22;varwriteback-iv-p:r=wbp/11 db=1941/12;evaluate-iv-p:r=7/evp/12/3 ok=No db=1951/13;recref-iv-p:open=v1 set=rrp db=1961/11;transfer-iv-p:r=1/u1/20 db=1971/21;clearinit-iv-p:clear=0//[] init=1//0 db=1981/1;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1912/11;assigntemp-iv-b:r=tab rt=No ta=1 db=1922/11;round-iv-b:line=3.33 total=21/2 saved=10 db=1932/22;varwriteback-iv-b:r=wbb/11 db=1942/12;evaluate-iv-b:r=7/evb/12/3 ok=No db=1952/13;recref-iv-b:open=v1 set=rrb db=1962/11;transfer-iv-b:r=1/u1/20 db=1972/21;clearinit-iv-b:clear=0//[] init=1//0 db=1982/1;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1913/11;assigntemp-iv-a:r=taa rt=No ta=1 db=1923/11;round-iv-a:line=3.33 total=21/2 saved=10 db=1933/22;varwriteback-iv-a:r=wba/11 db=1943/12;evaluate-iv-a:r=7/eva/12/3 ok=No db=1953/13;recref-iv-a:open=v1 set=rra db=1963/11;transfer-iv-a:r=1/u1/20 db=1973/21;clearinit-iv-a:clear=0//[] init=1//0 db=1983/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalV_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-iv-p,x-assigntemp-iv-p,x-round-iv-p,x-varwriteback-iv-p,x-evaluate-iv-p,x-recref-iv-p,x-transfer-iv-p,x-clearinit-iv-p,mf,x-assign-iv-b,x-assigntemp-iv-b,x-round-iv-b,x-varwriteback-iv-b,x-evaluate-iv-b,x-recref-iv-b,x-transfer-iv-b,x-clearinit-iv-b,ml,x-assign-iv-a,x-assigntemp-iv-a,x-round-iv-a,x-varwriteback-iv-a,x-evaluate-iv-a,x-recref-iv-a,x-transfer-iv-a,x-clearinit-iv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1911/11;assigntemp-iv-p:r=tap rt=No ta=1 db=1921/11;round-iv-p:line=3.33 total=21/2 saved=10 db=1931/22;varwriteback-iv-p:r=wbp/11 db=1941/12;evaluate-iv-p:r=7/evp/12/3 ok=No db=1951/13;recref-iv-p:open=v1 set=rrp db=1961/11;transfer-iv-p:r=1/u1/20 db=1971/21;clearinit-iv-p:clear=0//[] init=1//0 db=1981/1;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1912/11;assigntemp-iv-b:r=tab rt=No ta=1 db=1922/11;round-iv-b:line=3.33 total=21/2 saved=10 db=1932/22;varwriteback-iv-b:r=wbb/11 db=1942/12;evaluate-iv-b:r=7/evb/12/3 ok=No db=1952/13;recref-iv-b:open=v1 set=rrb db=1962/11;transfer-iv-b:r=1/u1/20 db=1972/21;clearinit-iv-b:clear=0//[] init=1//0 db=1982/1;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1913/11;assigntemp-iv-a:r=taa rt=No ta=1 db=1923/11;round-iv-a:line=3.33 total=21/2 saved=10 db=1933/22;varwriteback-iv-a:r=wba/11 db=1943/12;evaluate-iv-a:r=7/eva/12/3 ok=No db=1953/13;recref-iv-a:open=v1 set=rra db=1963/11;transfer-iv-a:r=1/u1/20 db=1973/21;clearinit-iv-a:clear=0//[] init=1//0 db=1983/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalV_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-iv-p,x-assigntemp-iv-p,x-round-iv-p,x-varwriteback-iv-p,x-evaluate-iv-p,x-recref-iv-p,x-transfer-iv-p,x-clearinit-iv-p,mf,x-assign-iv-b,x-assigntemp-iv-b,x-round-iv-b,x-varwriteback-iv-b,x-evaluate-iv-b,x-recref-iv-b,x-transfer-iv-b,x-clearinit-iv-b,mf,x-assign-iv-a,x-assigntemp-iv-a,x-round-iv-a,x-varwriteback-iv-a,x-evaluate-iv-a,x-recref-iv-a,x-transfer-iv-a,x-clearinit-iv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1911/11;assigntemp-iv-p:r=tap rt=No ta=1 db=1921/11;round-iv-p:line=3.33 total=21/2 saved=10 db=1931/22;varwriteback-iv-p:r=wbp/11 db=1941/12;evaluate-iv-p:r=7/evp/12/3 ok=No db=1951/13;recref-iv-p:open=v1 set=rrp db=1961/11;transfer-iv-p:r=1/u1/20 db=1971/21;clearinit-iv-p:clear=0//[] init=1//0 db=1981/1;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1912/11;assigntemp-iv-b:r=tab rt=No ta=1 db=1922/11;round-iv-b:line=3.33 total=21/2 saved=10 db=1932/22;varwriteback-iv-b:r=wbb/11 db=1942/12;evaluate-iv-b:r=7/evb/12/3 ok=No db=1952/13;recref-iv-b:open=v1 set=rrb db=1962/11;transfer-iv-b:r=1/u1/20 db=1972/21;clearinit-iv-b:clear=0//[] init=1//0 db=1982/1;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1913/11;assigntemp-iv-a:r=taa rt=No ta=1 db=1923/11;round-iv-a:line=3.33 total=21/2 saved=10 db=1933/22;varwriteback-iv-a:r=wba/11 db=1943/12;evaluate-iv-a:r=7/eva/12/3 ok=No db=1953/13;recref-iv-a:open=v1 set=rra db=1963/11;transfer-iv-a:r=1/u1/20 db=1973/21;clearinit-iv-a:clear=0//[] init=1//0 db=1983/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalV_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-iv-p,x-assigntemp-iv-p,x-round-iv-p,x-varwriteback-iv-p,x-evaluate-iv-p,x-recref-iv-p,x-transfer-iv-p,x-clearinit-iv-p,mf,x-assign-iv-b,x-assigntemp-iv-b,x-round-iv-b,x-varwriteback-iv-b,x-evaluate-iv-b,x-recref-iv-b,x-transfer-iv-b,x-clearinit-iv-b,ml,x-assign-iv-a,x-assigntemp-iv-a,x-round-iv-a,x-varwriteback-iv-a,x-evaluate-iv-a,x-recref-iv-a,x-transfer-iv-a,x-clearinit-iv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=25 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1911/11;assigntemp-iv-p:r=tap rt=No ta=1 db=1921/11;round-iv-p:line=3.33 total=21/2 saved=10 db=1931/22;varwriteback-iv-p:r=wbp/11 db=1941/12;evaluate-iv-p:r=7/evp/12/3 ok=No db=1951/13;recref-iv-p:open=v1 set=rrp db=1961/11;transfer-iv-p:r=1/u1/20 db=1971/21;clearinit-iv-p:clear=0//[] init=1//0 db=1981/1;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1912/11;assigntemp-iv-b:r=tab rt=No ta=1 db=1922/11;round-iv-b:line=3.33 total=21/2 saved=10 db=1932/22;varwriteback-iv-b:r=wbb/11 db=1942/12;evaluate-iv-b:r=7/evb/12/3 ok=No db=1952/13;recref-iv-b:open=v1 set=rrb db=1962/11;transfer-iv-b:r=1/u1/20 db=1972/21;clearinit-iv-b:clear=0//[] init=1//0 db=1982/1;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1913/11;assigntemp-iv-a:r=taa rt=No ta=1 db=1923/11;round-iv-a:line=3.33 total=21/2 saved=10 db=1933/22;varwriteback-iv-a:r=wba/11 db=1943/12;evaluate-iv-a:r=7/eva/12/3 ok=No db=1953/13;recref-iv-a:open=v1 set=rra db=1963/11;transfer-iv-a:r=1/u1/20 db=1973/21;clearinit-iv-a:clear=0//[] init=1//0 db=1983/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalU_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-iu-p,w-assigntemp-iu-p,w-round-iu-p,w-varwriteback-iu-p,w-evaluate-iu-p,w-recref-iu-p,w-transfer-iu-p,w-clearinit-iu-p,mf,w-assign-iu-b,w-assigntemp-iu-b,w-round-iu-b,w-varwriteback-iu-b,w-evaluate-iu-b,w-recref-iu-b,w-transfer-iu-b,w-clearinit-iu-b,mf,w-assign-iu-a,w-assigntemp-iu-a,w-round-iu-a,w-varwriteback-iu-a,w-evaluate-iu-a,w-recref-iu-a,w-transfer-iu-a,w-clearinit-iu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iu-p:r=tap rt=No ta=1;round-iu-p:line=6.67 total=40/2 saved=20;varwriteback-iu-p:r=wbp/21;evaluate-iu-p:r=7/evp/12/3 ok=No;recref-iu-p:open=u1 set=rrp;transfer-iu-p:r=1/v1/10;clearinit-iu-p:clear=0//[] init=1//0;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iu-b:r=tab rt=No ta=1;round-iu-b:line=6.67 total=40/2 saved=20;varwriteback-iu-b:r=wbb/21;evaluate-iu-b:r=7/evb/12/3 ok=No;recref-iu-b:open=u1 set=rrb;transfer-iu-b:r=1/v1/10;clearinit-iu-b:clear=0//[] init=1//0;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iu-a:r=taa rt=No ta=1;round-iu-a:line=6.67 total=40/2 saved=20;varwriteback-iu-a:r=wba/21;evaluate-iu-a:r=7/eva/12/3 ok=No;recref-iu-a:open=u1 set=rra;transfer-iu-a:r=1/v1/10;clearinit-iu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalU_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-iu-p,w-assigntemp-iu-p,w-round-iu-p,w-varwriteback-iu-p,w-evaluate-iu-p,w-recref-iu-p,w-transfer-iu-p,w-clearinit-iu-p,mf,w-assign-iu-b,w-assigntemp-iu-b,w-round-iu-b,w-varwriteback-iu-b,w-evaluate-iu-b,w-recref-iu-b,w-transfer-iu-b,w-clearinit-iu-b,ml,w-assign-iu-a,w-assigntemp-iu-a,w-round-iu-a,w-varwriteback-iu-a,w-evaluate-iu-a,w-recref-iu-a,w-transfer-iu-a,w-clearinit-iu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iu-p:r=tap rt=No ta=1;round-iu-p:line=6.67 total=40/2 saved=20;varwriteback-iu-p:r=wbp/21;evaluate-iu-p:r=7/evp/12/3 ok=No;recref-iu-p:open=u1 set=rrp;transfer-iu-p:r=1/v1/10;clearinit-iu-p:clear=0//[] init=1//0;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iu-b:r=tab rt=No ta=1;round-iu-b:line=6.67 total=40/2 saved=20;varwriteback-iu-b:r=wbb/21;evaluate-iu-b:r=7/evb/12/3 ok=No;recref-iu-b:open=u1 set=rrb;transfer-iu-b:r=1/v1/10;clearinit-iu-b:clear=0//[] init=1//0;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iu-a:r=taa rt=No ta=1;round-iu-a:line=6.67 total=40/2 saved=20;varwriteback-iu-a:r=wba/21;evaluate-iu-a:r=7/eva/12/3 ok=No;recref-iu-a:open=u1 set=rra;transfer-iu-a:r=1/v1/10;clearinit-iu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalU_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-iu-p,w-assigntemp-iu-p,w-round-iu-p,w-varwriteback-iu-p,w-evaluate-iu-p,w-recref-iu-p,w-transfer-iu-p,w-clearinit-iu-p,mf,w-assign-iu-b,w-assigntemp-iu-b,w-round-iu-b,w-varwriteback-iu-b,w-evaluate-iu-b,w-recref-iu-b,w-transfer-iu-b,w-clearinit-iu-b,mf,w-assign-iu-a,w-assigntemp-iu-a,w-round-iu-a,w-varwriteback-iu-a,w-evaluate-iu-a,w-recref-iu-a,w-transfer-iu-a,w-clearinit-iu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iu-p:r=tap rt=No ta=1;round-iu-p:line=6.67 total=40/2 saved=20;varwriteback-iu-p:r=wbp/21;evaluate-iu-p:r=7/evp/12/3 ok=No;recref-iu-p:open=u1 set=rrp;transfer-iu-p:r=1/v1/10;clearinit-iu-p:clear=0//[] init=1//0;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iu-b:r=tab rt=No ta=1;round-iu-b:line=6.67 total=40/2 saved=20;varwriteback-iu-b:r=wbb/21;evaluate-iu-b:r=7/evb/12/3 ok=No;recref-iu-b:open=u1 set=rrb;transfer-iu-b:r=1/v1/10;clearinit-iu-b:clear=0//[] init=1//0;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iu-a:r=taa rt=No ta=1;round-iu-a:line=6.67 total=40/2 saved=20;varwriteback-iu-a:r=wba/21;evaluate-iu-a:r=7/eva/12/3 ok=No;recref-iu-a:open=u1 set=rra;transfer-iu-a:r=1/v1/10;clearinit-iu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalU_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-iu-p,w-assigntemp-iu-p,w-round-iu-p,w-varwriteback-iu-p,w-evaluate-iu-p,w-recref-iu-p,w-transfer-iu-p,w-clearinit-iu-p,mf,w-assign-iu-b,w-assigntemp-iu-b,w-round-iu-b,w-varwriteback-iu-b,w-evaluate-iu-b,w-recref-iu-b,w-transfer-iu-b,w-clearinit-iu-b,ml,w-assign-iu-a,w-assigntemp-iu-a,w-round-iu-a,w-varwriteback-iu-a,w-evaluate-iu-a,w-recref-iu-a,w-transfer-iu-a,w-clearinit-iu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iu-p:r=tap rt=No ta=1;round-iu-p:line=6.67 total=40/2 saved=20;varwriteback-iu-p:r=wbp/21;evaluate-iu-p:r=7/evp/12/3 ok=No;recref-iu-p:open=u1 set=rrp;transfer-iu-p:r=1/v1/10;clearinit-iu-p:clear=0//[] init=1//0;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iu-b:r=tab rt=No ta=1;round-iu-b:line=6.67 total=40/2 saved=20;varwriteback-iu-b:r=wbb/21;evaluate-iu-b:r=7/evb/12/3 ok=No;recref-iu-b:open=u1 set=rrb;transfer-iu-b:r=1/v1/10;clearinit-iu-b:clear=0//[] init=1//0;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iu-a:r=taa rt=No ta=1;round-iu-a:line=6.67 total=40/2 saved=20;varwriteback-iu-a:r=wba/21;evaluate-iu-a:r=7/eva/12/3 ok=No;recref-iu-a:open=u1 set=rra;transfer-iu-a:r=1/v1/10;clearinit-iu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalU_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-iu-p,x-assigntemp-iu-p,x-round-iu-p,x-varwriteback-iu-p,x-evaluate-iu-p,x-recref-iu-p,x-transfer-iu-p,x-clearinit-iu-p,mf,x-assign-iu-b,x-assigntemp-iu-b,x-round-iu-b,x-varwriteback-iu-b,x-evaluate-iu-b,x-recref-iu-b,x-transfer-iu-b,x-clearinit-iu-b,mf,x-assign-iu-a,x-assigntemp-iu-a,x-round-iu-a,x-varwriteback-iu-a,x-evaluate-iu-a,x-recref-iu-a,x-transfer-iu-a,x-clearinit-iu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=2011/21;assigntemp-iu-p:r=tap rt=No ta=1 db=2021/21;round-iu-p:line=6.67 total=41/2 saved=20 db=2031/42;varwriteback-iu-p:r=wbp/21 db=2041/22;evaluate-iu-p:r=7/evp/12/3 ok=No db=2051/13;recref-iu-p:open=u1 set=rrp db=2061/21;transfer-iu-p:r=1/v1/10 db=2071/11;clearinit-iu-p:clear=0//[] init=1//0 db=2081/1;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=2012/21;assigntemp-iu-b:r=tab rt=No ta=1 db=2022/21;round-iu-b:line=6.67 total=41/2 saved=20 db=2032/42;varwriteback-iu-b:r=wbb/21 db=2042/22;evaluate-iu-b:r=7/evb/12/3 ok=No db=2052/13;recref-iu-b:open=u1 set=rrb db=2062/21;transfer-iu-b:r=1/v1/10 db=2072/11;clearinit-iu-b:clear=0//[] init=1//0 db=2082/1;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=2013/21;assigntemp-iu-a:r=taa rt=No ta=1 db=2023/21;round-iu-a:line=6.67 total=41/2 saved=20 db=2033/42;varwriteback-iu-a:r=wba/21 db=2043/22;evaluate-iu-a:r=7/eva/12/3 ok=No db=2053/13;recref-iu-a:open=u1 set=rra db=2063/21;transfer-iu-a:r=1/v1/10 db=2073/11;clearinit-iu-a:clear=0//[] init=1//0 db=2083/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalU_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-iu-p,x-assigntemp-iu-p,x-round-iu-p,x-varwriteback-iu-p,x-evaluate-iu-p,x-recref-iu-p,x-transfer-iu-p,x-clearinit-iu-p,mf,x-assign-iu-b,x-assigntemp-iu-b,x-round-iu-b,x-varwriteback-iu-b,x-evaluate-iu-b,x-recref-iu-b,x-transfer-iu-b,x-clearinit-iu-b,ml,x-assign-iu-a,x-assigntemp-iu-a,x-round-iu-a,x-varwriteback-iu-a,x-evaluate-iu-a,x-recref-iu-a,x-transfer-iu-a,x-clearinit-iu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=2011/21;assigntemp-iu-p:r=tap rt=No ta=1 db=2021/21;round-iu-p:line=6.67 total=41/2 saved=20 db=2031/42;varwriteback-iu-p:r=wbp/21 db=2041/22;evaluate-iu-p:r=7/evp/12/3 ok=No db=2051/13;recref-iu-p:open=u1 set=rrp db=2061/21;transfer-iu-p:r=1/v1/10 db=2071/11;clearinit-iu-p:clear=0//[] init=1//0 db=2081/1;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=2012/21;assigntemp-iu-b:r=tab rt=No ta=1 db=2022/21;round-iu-b:line=6.67 total=41/2 saved=20 db=2032/42;varwriteback-iu-b:r=wbb/21 db=2042/22;evaluate-iu-b:r=7/evb/12/3 ok=No db=2052/13;recref-iu-b:open=u1 set=rrb db=2062/21;transfer-iu-b:r=1/v1/10 db=2072/11;clearinit-iu-b:clear=0//[] init=1//0 db=2082/1;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=2013/21;assigntemp-iu-a:r=taa rt=No ta=1 db=2023/21;round-iu-a:line=6.67 total=41/2 saved=20 db=2033/42;varwriteback-iu-a:r=wba/21 db=2043/22;evaluate-iu-a:r=7/eva/12/3 ok=No db=2053/13;recref-iu-a:open=u1 set=rra db=2063/21;transfer-iu-a:r=1/v1/10 db=2073/11;clearinit-iu-a:clear=0//[] init=1//0 db=2083/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalU_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-iu-p,x-assigntemp-iu-p,x-round-iu-p,x-varwriteback-iu-p,x-evaluate-iu-p,x-recref-iu-p,x-transfer-iu-p,x-clearinit-iu-p,mf,x-assign-iu-b,x-assigntemp-iu-b,x-round-iu-b,x-varwriteback-iu-b,x-evaluate-iu-b,x-recref-iu-b,x-transfer-iu-b,x-clearinit-iu-b,mf,x-assign-iu-a,x-assigntemp-iu-a,x-round-iu-a,x-varwriteback-iu-a,x-evaluate-iu-a,x-recref-iu-a,x-transfer-iu-a,x-clearinit-iu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=2011/21;assigntemp-iu-p:r=tap rt=No ta=1 db=2021/21;round-iu-p:line=6.67 total=41/2 saved=20 db=2031/42;varwriteback-iu-p:r=wbp/21 db=2041/22;evaluate-iu-p:r=7/evp/12/3 ok=No db=2051/13;recref-iu-p:open=u1 set=rrp db=2061/21;transfer-iu-p:r=1/v1/10 db=2071/11;clearinit-iu-p:clear=0//[] init=1//0 db=2081/1;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=2012/21;assigntemp-iu-b:r=tab rt=No ta=1 db=2022/21;round-iu-b:line=6.67 total=41/2 saved=20 db=2032/42;varwriteback-iu-b:r=wbb/21 db=2042/22;evaluate-iu-b:r=7/evb/12/3 ok=No db=2052/13;recref-iu-b:open=u1 set=rrb db=2062/21;transfer-iu-b:r=1/v1/10 db=2072/11;clearinit-iu-b:clear=0//[] init=1//0 db=2082/1;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=2013/21;assigntemp-iu-a:r=taa rt=No ta=1 db=2023/21;round-iu-a:line=6.67 total=41/2 saved=20 db=2033/42;varwriteback-iu-a:r=wba/21 db=2043/22;evaluate-iu-a:r=7/eva/12/3 ok=No db=2053/13;recref-iu-a:open=u1 set=rra db=2063/21;transfer-iu-a:r=1/v1/10 db=2073/11;clearinit-iu-a:clear=0//[] init=1//0 db=2083/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_DeepGlobalU_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-iu-p,x-assigntemp-iu-p,x-round-iu-p,x-varwriteback-iu-p,x-evaluate-iu-p,x-recref-iu-p,x-transfer-iu-p,x-clearinit-iu-p,mf,x-assign-iu-b,x-assigntemp-iu-b,x-round-iu-b,x-varwriteback-iu-b,x-evaluate-iu-b,x-recref-iu-b,x-transfer-iu-b,x-clearinit-iu-b,ml,x-assign-iu-a,x-assigntemp-iu-a,x-round-iu-a,x-varwriteback-iu-a,x-evaluate-iu-a,x-recref-iu-a,x-transfer-iu-a,x-clearinit-iu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=25;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=2011/21;assigntemp-iu-p:r=tap rt=No ta=1 db=2021/21;round-iu-p:line=6.67 total=41/2 saved=20 db=2031/42;varwriteback-iu-p:r=wbp/21 db=2041/22;evaluate-iu-p:r=7/evp/12/3 ok=No db=2051/13;recref-iu-p:open=u1 set=rrp db=2061/21;transfer-iu-p:r=1/v1/10 db=2071/11;clearinit-iu-p:clear=0//[] init=1//0 db=2081/1;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=2012/21;assigntemp-iu-b:r=tab rt=No ta=1 db=2022/21;round-iu-b:line=6.67 total=41/2 saved=20 db=2032/42;varwriteback-iu-b:r=wbb/21 db=2042/22;evaluate-iu-b:r=7/evb/12/3 ok=No db=2052/13;recref-iu-b:open=u1 set=rrb db=2062/21;transfer-iu-b:r=1/v1/10 db=2072/11;clearinit-iu-b:clear=0//[] init=1//0 db=2082/1;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=2013/21;assigntemp-iu-a:r=taa rt=No ta=1 db=2023/21;round-iu-a:line=6.67 total=41/2 saved=20 db=2033/42;varwriteback-iu-a:r=wba/21 db=2043/22;evaluate-iu-a:r=7/eva/12/3 ok=No db=2053/13;recref-iu-a:open=u1 set=rra db=2063/21;transfer-iu-a:r=1/v1/10 db=2073/11;clearinit-iu-a:clear=0//[] init=1//0 db=2083/1;');
        Observer.Expect('caller rows', 'after v=1 u=25');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=25 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssign_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tlv-p,w-assign-tlu-p,w-assign-tgv-p,w-assign-tgu-p,w-assign-tm-p,w-assign-gm-p,w-assign-gv-p,w-assign-gu-p,w-assign-iv-p,w-assign-iu-p,mf,w-assign-tlv-b,w-assign-tlu-b,w-assign-tgv-b,w-assign-tgu-b,w-assign-tm-b,w-assign-gm-b,w-assign-gv-b,w-assign-gu-b,w-assign-iv-b,w-assign-iu-b,mf,w-assign-tlv-a,w-assign-tlu-a,w-assign-tgv-a,w-assign-tgu-a,w-assign-tm-a,w-assign-gm-a,w-assign-gv-a,w-assign-gu-a,w-assign-iv-a,w-assign-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssign_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assign-tlv-p,w-assign-tlu-p,w-assign-tgv-p,w-assign-tgu-p,w-assign-tm-p,w-assign-gm-p,w-assign-gv-p,w-assign-gu-p,w-assign-iv-p,w-assign-iu-p,mf,w-assign-tlv-b,w-assign-tlu-b,w-assign-tgv-b,w-assign-tgu-b,w-assign-tm-b,w-assign-gm-b,w-assign-gv-b,w-assign-gu-b,w-assign-iv-b,w-assign-iu-b,ml,w-assign-tlv-a,w-assign-tlu-a,w-assign-tgv-a,w-assign-tgu-a,w-assign-tm-a,w-assign-gm-a,w-assign-gv-a,w-assign-gu-a,w-assign-iv-a,w-assign-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssign_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tlv-p,w-assign-tlu-p,w-assign-tgv-p,w-assign-tgu-p,w-assign-tm-p,w-assign-gm-p,w-assign-gv-p,w-assign-gu-p,w-assign-iv-p,w-assign-iu-p,mf,w-assign-tlv-b,w-assign-tlu-b,w-assign-tgv-b,w-assign-tgu-b,w-assign-tm-b,w-assign-gm-b,w-assign-gv-b,w-assign-gu-b,w-assign-iv-b,w-assign-iu-b,mf,w-assign-tlv-a,w-assign-tlu-a,w-assign-tgv-a,w-assign-tgu-a,w-assign-tm-a,w-assign-gm-a,w-assign-gv-a,w-assign-gu-a,w-assign-iv-a,w-assign-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssign_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assign-tlv-p,w-assign-tlu-p,w-assign-tgv-p,w-assign-tgu-p,w-assign-tm-p,w-assign-gm-p,w-assign-gv-p,w-assign-gu-p,w-assign-iv-p,w-assign-iu-p,mf,w-assign-tlv-b,w-assign-tlu-b,w-assign-tgv-b,w-assign-tgu-b,w-assign-tm-b,w-assign-gm-b,w-assign-gv-b,w-assign-gu-b,w-assign-iv-b,w-assign-iu-b,ml,w-assign-tlv-a,w-assign-tlu-a,w-assign-tgv-a,w-assign-tgu-a,w-assign-tm-a,w-assign-gm-a,w-assign-gv-a,w-assign-gu-a,w-assign-iv-a,w-assign-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssign_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tlv-p,x-assign-tlu-p,x-assign-tgv-p,x-assign-tgu-p,x-assign-tm-p,x-assign-gm-p,x-assign-gv-p,x-assign-gu-p,x-assign-iv-p,x-assign-iu-p,mf,x-assign-tlv-b,x-assign-tlu-b,x-assign-tgv-b,x-assign-tgu-b,x-assign-tm-b,x-assign-gm-b,x-assign-gv-b,x-assign-gu-b,x-assign-iv-b,x-assign-iu-b,mf,x-assign-tlv-a,x-assign-tlu-a,x-assign-tgv-a,x-assign-tgu-a,x-assign-tm-a,x-assign-gm-a,x-assign-gv-a,x-assign-gu-a,x-assign-iv-a,x-assign-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssign_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assign-tlv-p,x-assign-tlu-p,x-assign-tgv-p,x-assign-tgu-p,x-assign-tm-p,x-assign-gm-p,x-assign-gv-p,x-assign-gu-p,x-assign-iv-p,x-assign-iu-p,mf,x-assign-tlv-b,x-assign-tlu-b,x-assign-tgv-b,x-assign-tgu-b,x-assign-tm-b,x-assign-gm-b,x-assign-gv-b,x-assign-gu-b,x-assign-iv-b,x-assign-iu-b,ml,x-assign-tlv-a,x-assign-tlu-a,x-assign-tgv-a,x-assign-tgu-a,x-assign-tm-a,x-assign-gm-a,x-assign-gv-a,x-assign-gu-a,x-assign-iv-a,x-assign-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssign_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tlv-p,x-assign-tlu-p,x-assign-tgv-p,x-assign-tgu-p,x-assign-tm-p,x-assign-gm-p,x-assign-gv-p,x-assign-gu-p,x-assign-iv-p,x-assign-iu-p,mf,x-assign-tlv-b,x-assign-tlu-b,x-assign-tgv-b,x-assign-tgu-b,x-assign-tm-b,x-assign-gm-b,x-assign-gv-b,x-assign-gu-b,x-assign-iv-b,x-assign-iu-b,mf,x-assign-tlv-a,x-assign-tlu-a,x-assign-tgv-a,x-assign-tgu-a,x-assign-tm-a,x-assign-gm-a,x-assign-gv-a,x-assign-gu-a,x-assign-iv-a,x-assign-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssign_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assign-tlv-p,x-assign-tlu-p,x-assign-tgv-p,x-assign-tgu-p,x-assign-tm-p,x-assign-gm-p,x-assign-gv-p,x-assign-gu-p,x-assign-iv-p,x-assign-iu-p,mf,x-assign-tlv-b,x-assign-tlu-b,x-assign-tgv-b,x-assign-tgu-b,x-assign-tm-b,x-assign-gm-b,x-assign-gv-b,x-assign-gu-b,x-assign-iv-b,x-assign-iu-b,ml,x-assign-tlv-a,x-assign-tlu-a,x-assign-tgv-a,x-assign-tgu-a,x-assign-tm-a,x-assign-gm-a,x-assign-gv-a,x-assign-gu-a,x-assign-iv-a,x-assign-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssignTemp_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assigntemp-tlv-p,w-assigntemp-tlu-p,w-assigntemp-tgv-p,w-assigntemp-tgu-p,w-assigntemp-tm-p,w-assigntemp-gm-p,w-assigntemp-gv-p,w-assigntemp-gu-p,w-assigntemp-iv-p,w-assigntemp-iu-p,mf,w-assigntemp-tlv-b,w-assigntemp-tlu-b,w-assigntemp-tgv-b,w-assigntemp-tgu-b,w-assigntemp-tm-b,w-assigntemp-gm-b,w-assigntemp-gv-b,w-assigntemp-gu-b,w-assigntemp-iv-b,w-assigntemp-iu-b,mf,w-assigntemp-tlv-a,w-assigntemp-tlu-a,w-assigntemp-tgv-a,w-assigntemp-tgu-a,w-assigntemp-tm-a,w-assigntemp-gm-a,w-assigntemp-gv-a,w-assigntemp-gu-a,w-assigntemp-iv-a,w-assigntemp-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssignTemp_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-assigntemp-tlv-p,w-assigntemp-tlu-p,w-assigntemp-tgv-p,w-assigntemp-tgu-p,w-assigntemp-tm-p,w-assigntemp-gm-p,w-assigntemp-gv-p,w-assigntemp-gu-p,w-assigntemp-iv-p,w-assigntemp-iu-p,mf,w-assigntemp-tlv-b,w-assigntemp-tlu-b,w-assigntemp-tgv-b,w-assigntemp-tgu-b,w-assigntemp-tm-b,w-assigntemp-gm-b,w-assigntemp-gv-b,w-assigntemp-gu-b,w-assigntemp-iv-b,w-assigntemp-iu-b,ml,w-assigntemp-tlv-a,w-assigntemp-tlu-a,w-assigntemp-tgv-a,w-assigntemp-tgu-a,w-assigntemp-tm-a,w-assigntemp-gm-a,w-assigntemp-gv-a,w-assigntemp-gu-a,w-assigntemp-iv-a,w-assigntemp-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssignTemp_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assigntemp-tlv-p,w-assigntemp-tlu-p,w-assigntemp-tgv-p,w-assigntemp-tgu-p,w-assigntemp-tm-p,w-assigntemp-gm-p,w-assigntemp-gv-p,w-assigntemp-gu-p,w-assigntemp-iv-p,w-assigntemp-iu-p,mf,w-assigntemp-tlv-b,w-assigntemp-tlu-b,w-assigntemp-tgv-b,w-assigntemp-tgu-b,w-assigntemp-tm-b,w-assigntemp-gm-b,w-assigntemp-gv-b,w-assigntemp-gu-b,w-assigntemp-iv-b,w-assigntemp-iu-b,mf,w-assigntemp-tlv-a,w-assigntemp-tlu-a,w-assigntemp-tgv-a,w-assigntemp-tgu-a,w-assigntemp-tm-a,w-assigntemp-gm-a,w-assigntemp-gv-a,w-assigntemp-gu-a,w-assigntemp-iv-a,w-assigntemp-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssignTemp_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-assigntemp-tlv-p,w-assigntemp-tlu-p,w-assigntemp-tgv-p,w-assigntemp-tgu-p,w-assigntemp-tm-p,w-assigntemp-gm-p,w-assigntemp-gv-p,w-assigntemp-gu-p,w-assigntemp-iv-p,w-assigntemp-iu-p,mf,w-assigntemp-tlv-b,w-assigntemp-tlu-b,w-assigntemp-tgv-b,w-assigntemp-tgu-b,w-assigntemp-tm-b,w-assigntemp-gm-b,w-assigntemp-gv-b,w-assigntemp-gu-b,w-assigntemp-iv-b,w-assigntemp-iu-b,ml,w-assigntemp-tlv-a,w-assigntemp-tlu-a,w-assigntemp-tgv-a,w-assigntemp-tgu-a,w-assigntemp-tm-a,w-assigntemp-gm-a,w-assigntemp-gv-a,w-assigntemp-gu-a,w-assigntemp-iv-a,w-assigntemp-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssignTemp_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assigntemp-tlv-p,x-assigntemp-tlu-p,x-assigntemp-tgv-p,x-assigntemp-tgu-p,x-assigntemp-tm-p,x-assigntemp-gm-p,x-assigntemp-gv-p,x-assigntemp-gu-p,x-assigntemp-iv-p,x-assigntemp-iu-p,mf,x-assigntemp-tlv-b,x-assigntemp-tlu-b,x-assigntemp-tgv-b,x-assigntemp-tgu-b,x-assigntemp-tm-b,x-assigntemp-gm-b,x-assigntemp-gv-b,x-assigntemp-gu-b,x-assigntemp-iv-b,x-assigntemp-iu-b,mf,x-assigntemp-tlv-a,x-assigntemp-tlu-a,x-assigntemp-tgv-a,x-assigntemp-tgu-a,x-assigntemp-tm-a,x-assigntemp-gm-a,x-assigntemp-gv-a,x-assigntemp-gu-a,x-assigntemp-iv-a,x-assigntemp-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssignTemp_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-assigntemp-tlv-p,x-assigntemp-tlu-p,x-assigntemp-tgv-p,x-assigntemp-tgu-p,x-assigntemp-tm-p,x-assigntemp-gm-p,x-assigntemp-gv-p,x-assigntemp-gu-p,x-assigntemp-iv-p,x-assigntemp-iu-p,mf,x-assigntemp-tlv-b,x-assigntemp-tlu-b,x-assigntemp-tgv-b,x-assigntemp-tgu-b,x-assigntemp-tm-b,x-assigntemp-gm-b,x-assigntemp-gv-b,x-assigntemp-gu-b,x-assigntemp-iv-b,x-assigntemp-iu-b,ml,x-assigntemp-tlv-a,x-assigntemp-tlu-a,x-assigntemp-tgv-a,x-assigntemp-tgu-a,x-assigntemp-tm-a,x-assigntemp-gm-a,x-assigntemp-gv-a,x-assigntemp-gu-a,x-assigntemp-iv-a,x-assigntemp-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssignTemp_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assigntemp-tlv-p,x-assigntemp-tlu-p,x-assigntemp-tgv-p,x-assigntemp-tgu-p,x-assigntemp-tm-p,x-assigntemp-gm-p,x-assigntemp-gv-p,x-assigntemp-gu-p,x-assigntemp-iv-p,x-assigntemp-iu-p,mf,x-assigntemp-tlv-b,x-assigntemp-tlu-b,x-assigntemp-tgv-b,x-assigntemp-tgu-b,x-assigntemp-tm-b,x-assigntemp-gm-b,x-assigntemp-gv-b,x-assigntemp-gu-b,x-assigntemp-iv-b,x-assigntemp-iu-b,mf,x-assigntemp-tlv-a,x-assigntemp-tlu-a,x-assigntemp-tgv-a,x-assigntemp-tgu-a,x-assigntemp-tm-a,x-assigntemp-gm-a,x-assigntemp-gv-a,x-assigntemp-gu-a,x-assigntemp-iv-a,x-assigntemp-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindAssignTemp_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-assigntemp-tlv-p,x-assigntemp-tlu-p,x-assigntemp-tgv-p,x-assigntemp-tgu-p,x-assigntemp-tm-p,x-assigntemp-gm-p,x-assigntemp-gv-p,x-assigntemp-gu-p,x-assigntemp-iv-p,x-assigntemp-iu-p,mf,x-assigntemp-tlv-b,x-assigntemp-tlu-b,x-assigntemp-tgv-b,x-assigntemp-tgu-b,x-assigntemp-tm-b,x-assigntemp-gm-b,x-assigntemp-gv-b,x-assigntemp-gu-b,x-assigntemp-iv-b,x-assigntemp-iu-b,ml,x-assigntemp-tlv-a,x-assigntemp-tlu-a,x-assigntemp-tgv-a,x-assigntemp-tgu-a,x-assigntemp-tm-a,x-assigntemp-gm-a,x-assigntemp-gv-a,x-assigntemp-gu-a,x-assigntemp-iv-a,x-assigntemp-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRound_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-round-tlv-p,w-round-tlu-p,w-round-tgv-p,w-round-tgu-p,w-round-tm-p,w-round-gm-p,w-round-gv-p,w-round-gu-p,w-round-iv-p,w-round-iu-p,mf,w-round-tlv-b,w-round-tlu-b,w-round-tgv-b,w-round-tgu-b,w-round-tm-b,w-round-gm-b,w-round-gv-b,w-round-gu-b,w-round-iv-b,w-round-iu-b,mf,w-round-tlv-a,w-round-tlu-a,w-round-tgv-a,w-round-tgu-a,w-round-tm-a,w-round-gm-a,w-round-gv-a,w-round-gu-a,w-round-iv-a,w-round-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRound_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-round-tlv-p,w-round-tlu-p,w-round-tgv-p,w-round-tgu-p,w-round-tm-p,w-round-gm-p,w-round-gv-p,w-round-gu-p,w-round-iv-p,w-round-iu-p,mf,w-round-tlv-b,w-round-tlu-b,w-round-tgv-b,w-round-tgu-b,w-round-tm-b,w-round-gm-b,w-round-gv-b,w-round-gu-b,w-round-iv-b,w-round-iu-b,ml,w-round-tlv-a,w-round-tlu-a,w-round-tgv-a,w-round-tgu-a,w-round-tm-a,w-round-gm-a,w-round-gv-a,w-round-gu-a,w-round-iv-a,w-round-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRound_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-round-tlv-p,w-round-tlu-p,w-round-tgv-p,w-round-tgu-p,w-round-tm-p,w-round-gm-p,w-round-gv-p,w-round-gu-p,w-round-iv-p,w-round-iu-p,mf,w-round-tlv-b,w-round-tlu-b,w-round-tgv-b,w-round-tgu-b,w-round-tm-b,w-round-gm-b,w-round-gv-b,w-round-gu-b,w-round-iv-b,w-round-iu-b,mf,w-round-tlv-a,w-round-tlu-a,w-round-tgv-a,w-round-tgu-a,w-round-tm-a,w-round-gm-a,w-round-gv-a,w-round-gu-a,w-round-iv-a,w-round-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRound_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-round-tlv-p,w-round-tlu-p,w-round-tgv-p,w-round-tgu-p,w-round-tm-p,w-round-gm-p,w-round-gv-p,w-round-gu-p,w-round-iv-p,w-round-iu-p,mf,w-round-tlv-b,w-round-tlu-b,w-round-tgv-b,w-round-tgu-b,w-round-tm-b,w-round-gm-b,w-round-gv-b,w-round-gu-b,w-round-iv-b,w-round-iu-b,ml,w-round-tlv-a,w-round-tlu-a,w-round-tgv-a,w-round-tgu-a,w-round-tm-a,w-round-gm-a,w-round-gv-a,w-round-gu-a,w-round-iv-a,w-round-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRound_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-round-tlv-p,x-round-tlu-p,x-round-tgv-p,x-round-tgu-p,x-round-tm-p,x-round-gm-p,x-round-gv-p,x-round-gu-p,x-round-iv-p,x-round-iu-p,mf,x-round-tlv-b,x-round-tlu-b,x-round-tgv-b,x-round-tgu-b,x-round-tm-b,x-round-gm-b,x-round-gv-b,x-round-gu-b,x-round-iv-b,x-round-iu-b,mf,x-round-tlv-a,x-round-tlu-a,x-round-tgv-a,x-round-tgu-a,x-round-tm-a,x-round-gm-a,x-round-gv-a,x-round-gu-a,x-round-iv-a,x-round-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRound_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-round-tlv-p,x-round-tlu-p,x-round-tgv-p,x-round-tgu-p,x-round-tm-p,x-round-gm-p,x-round-gv-p,x-round-gu-p,x-round-iv-p,x-round-iu-p,mf,x-round-tlv-b,x-round-tlu-b,x-round-tgv-b,x-round-tgu-b,x-round-tm-b,x-round-gm-b,x-round-gv-b,x-round-gu-b,x-round-iv-b,x-round-iu-b,ml,x-round-tlv-a,x-round-tlu-a,x-round-tgv-a,x-round-tgu-a,x-round-tm-a,x-round-gm-a,x-round-gv-a,x-round-gu-a,x-round-iv-a,x-round-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRound_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-round-tlv-p,x-round-tlu-p,x-round-tgv-p,x-round-tgu-p,x-round-tm-p,x-round-gm-p,x-round-gv-p,x-round-gu-p,x-round-iv-p,x-round-iu-p,mf,x-round-tlv-b,x-round-tlu-b,x-round-tgv-b,x-round-tgu-b,x-round-tm-b,x-round-gm-b,x-round-gv-b,x-round-gu-b,x-round-iv-b,x-round-iu-b,mf,x-round-tlv-a,x-round-tlu-a,x-round-tgv-a,x-round-tgu-a,x-round-tm-a,x-round-gm-a,x-round-gv-a,x-round-gu-a,x-round-iv-a,x-round-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRound_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-round-tlv-p,x-round-tlu-p,x-round-tgv-p,x-round-tgu-p,x-round-tm-p,x-round-gm-p,x-round-gv-p,x-round-gu-p,x-round-iv-p,x-round-iu-p,mf,x-round-tlv-b,x-round-tlu-b,x-round-tgv-b,x-round-tgu-b,x-round-tm-b,x-round-gm-b,x-round-gv-b,x-round-gu-b,x-round-iv-b,x-round-iu-b,ml,x-round-tlv-a,x-round-tlu-a,x-round-tgv-a,x-round-tgu-a,x-round-tm-a,x-round-gm-a,x-round-gv-a,x-round-gu-a,x-round-iv-a,x-round-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindVarWriteBack_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-varwriteback-tlv-p,w-varwriteback-tlu-p,w-varwriteback-tgv-p,w-varwriteback-tgu-p,w-varwriteback-tm-p,w-varwriteback-gm-p,w-varwriteback-gv-p,w-varwriteback-gu-p,w-varwriteback-iv-p,w-varwriteback-iu-p,mf,w-varwriteback-tlv-b,w-varwriteback-tlu-b,w-varwriteback-tgv-b,w-varwriteback-tgu-b,w-varwriteback-tm-b,w-varwriteback-gm-b,w-varwriteback-gv-b,w-varwriteback-gu-b,w-varwriteback-iv-b,w-varwriteback-iu-b,mf,w-varwriteback-tlv-a,w-varwriteback-tlu-a,w-varwriteback-tgv-a,w-varwriteback-tgu-a,w-varwriteback-tm-a,w-varwriteback-gm-a,w-varwriteback-gv-a,w-varwriteback-gu-a,w-varwriteback-iv-a,w-varwriteback-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindVarWriteBack_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-varwriteback-tlv-p,w-varwriteback-tlu-p,w-varwriteback-tgv-p,w-varwriteback-tgu-p,w-varwriteback-tm-p,w-varwriteback-gm-p,w-varwriteback-gv-p,w-varwriteback-gu-p,w-varwriteback-iv-p,w-varwriteback-iu-p,mf,w-varwriteback-tlv-b,w-varwriteback-tlu-b,w-varwriteback-tgv-b,w-varwriteback-tgu-b,w-varwriteback-tm-b,w-varwriteback-gm-b,w-varwriteback-gv-b,w-varwriteback-gu-b,w-varwriteback-iv-b,w-varwriteback-iu-b,ml,w-varwriteback-tlv-a,w-varwriteback-tlu-a,w-varwriteback-tgv-a,w-varwriteback-tgu-a,w-varwriteback-tm-a,w-varwriteback-gm-a,w-varwriteback-gv-a,w-varwriteback-gu-a,w-varwriteback-iv-a,w-varwriteback-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindVarWriteBack_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-varwriteback-tlv-p,w-varwriteback-tlu-p,w-varwriteback-tgv-p,w-varwriteback-tgu-p,w-varwriteback-tm-p,w-varwriteback-gm-p,w-varwriteback-gv-p,w-varwriteback-gu-p,w-varwriteback-iv-p,w-varwriteback-iu-p,mf,w-varwriteback-tlv-b,w-varwriteback-tlu-b,w-varwriteback-tgv-b,w-varwriteback-tgu-b,w-varwriteback-tm-b,w-varwriteback-gm-b,w-varwriteback-gv-b,w-varwriteback-gu-b,w-varwriteback-iv-b,w-varwriteback-iu-b,mf,w-varwriteback-tlv-a,w-varwriteback-tlu-a,w-varwriteback-tgv-a,w-varwriteback-tgu-a,w-varwriteback-tm-a,w-varwriteback-gm-a,w-varwriteback-gv-a,w-varwriteback-gu-a,w-varwriteback-iv-a,w-varwriteback-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindVarWriteBack_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-varwriteback-tlv-p,w-varwriteback-tlu-p,w-varwriteback-tgv-p,w-varwriteback-tgu-p,w-varwriteback-tm-p,w-varwriteback-gm-p,w-varwriteback-gv-p,w-varwriteback-gu-p,w-varwriteback-iv-p,w-varwriteback-iu-p,mf,w-varwriteback-tlv-b,w-varwriteback-tlu-b,w-varwriteback-tgv-b,w-varwriteback-tgu-b,w-varwriteback-tm-b,w-varwriteback-gm-b,w-varwriteback-gv-b,w-varwriteback-gu-b,w-varwriteback-iv-b,w-varwriteback-iu-b,ml,w-varwriteback-tlv-a,w-varwriteback-tlu-a,w-varwriteback-tgv-a,w-varwriteback-tgu-a,w-varwriteback-tm-a,w-varwriteback-gm-a,w-varwriteback-gv-a,w-varwriteback-gu-a,w-varwriteback-iv-a,w-varwriteback-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindVarWriteBack_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-varwriteback-tlv-p,x-varwriteback-tlu-p,x-varwriteback-tgv-p,x-varwriteback-tgu-p,x-varwriteback-tm-p,x-varwriteback-gm-p,x-varwriteback-gv-p,x-varwriteback-gu-p,x-varwriteback-iv-p,x-varwriteback-iu-p,mf,x-varwriteback-tlv-b,x-varwriteback-tlu-b,x-varwriteback-tgv-b,x-varwriteback-tgu-b,x-varwriteback-tm-b,x-varwriteback-gm-b,x-varwriteback-gv-b,x-varwriteback-gu-b,x-varwriteback-iv-b,x-varwriteback-iu-b,mf,x-varwriteback-tlv-a,x-varwriteback-tlu-a,x-varwriteback-tgv-a,x-varwriteback-tgu-a,x-varwriteback-tm-a,x-varwriteback-gm-a,x-varwriteback-gv-a,x-varwriteback-gu-a,x-varwriteback-iv-a,x-varwriteback-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindVarWriteBack_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-varwriteback-tlv-p,x-varwriteback-tlu-p,x-varwriteback-tgv-p,x-varwriteback-tgu-p,x-varwriteback-tm-p,x-varwriteback-gm-p,x-varwriteback-gv-p,x-varwriteback-gu-p,x-varwriteback-iv-p,x-varwriteback-iu-p,mf,x-varwriteback-tlv-b,x-varwriteback-tlu-b,x-varwriteback-tgv-b,x-varwriteback-tgu-b,x-varwriteback-tm-b,x-varwriteback-gm-b,x-varwriteback-gv-b,x-varwriteback-gu-b,x-varwriteback-iv-b,x-varwriteback-iu-b,ml,x-varwriteback-tlv-a,x-varwriteback-tlu-a,x-varwriteback-tgv-a,x-varwriteback-tgu-a,x-varwriteback-tm-a,x-varwriteback-gm-a,x-varwriteback-gv-a,x-varwriteback-gu-a,x-varwriteback-iv-a,x-varwriteback-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindVarWriteBack_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-varwriteback-tlv-p,x-varwriteback-tlu-p,x-varwriteback-tgv-p,x-varwriteback-tgu-p,x-varwriteback-tm-p,x-varwriteback-gm-p,x-varwriteback-gv-p,x-varwriteback-gu-p,x-varwriteback-iv-p,x-varwriteback-iu-p,mf,x-varwriteback-tlv-b,x-varwriteback-tlu-b,x-varwriteback-tgv-b,x-varwriteback-tgu-b,x-varwriteback-tm-b,x-varwriteback-gm-b,x-varwriteback-gv-b,x-varwriteback-gu-b,x-varwriteback-iv-b,x-varwriteback-iu-b,mf,x-varwriteback-tlv-a,x-varwriteback-tlu-a,x-varwriteback-tgv-a,x-varwriteback-tgu-a,x-varwriteback-tm-a,x-varwriteback-gm-a,x-varwriteback-gv-a,x-varwriteback-gu-a,x-varwriteback-iv-a,x-varwriteback-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindVarWriteBack_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-varwriteback-tlv-p,x-varwriteback-tlu-p,x-varwriteback-tgv-p,x-varwriteback-tgu-p,x-varwriteback-tm-p,x-varwriteback-gm-p,x-varwriteback-gv-p,x-varwriteback-gu-p,x-varwriteback-iv-p,x-varwriteback-iu-p,mf,x-varwriteback-tlv-b,x-varwriteback-tlu-b,x-varwriteback-tgv-b,x-varwriteback-tgu-b,x-varwriteback-tm-b,x-varwriteback-gm-b,x-varwriteback-gv-b,x-varwriteback-gu-b,x-varwriteback-iv-b,x-varwriteback-iu-b,ml,x-varwriteback-tlv-a,x-varwriteback-tlu-a,x-varwriteback-tgv-a,x-varwriteback-tgu-a,x-varwriteback-tm-a,x-varwriteback-gm-a,x-varwriteback-gv-a,x-varwriteback-gu-a,x-varwriteback-iv-a,x-varwriteback-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindEvaluate_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-evaluate-tlv-p,w-evaluate-tlu-p,w-evaluate-tgv-p,w-evaluate-tgu-p,w-evaluate-tm-p,w-evaluate-gm-p,w-evaluate-gv-p,w-evaluate-gu-p,w-evaluate-iv-p,w-evaluate-iu-p,mf,w-evaluate-tlv-b,w-evaluate-tlu-b,w-evaluate-tgv-b,w-evaluate-tgu-b,w-evaluate-tm-b,w-evaluate-gm-b,w-evaluate-gv-b,w-evaluate-gu-b,w-evaluate-iv-b,w-evaluate-iu-b,mf,w-evaluate-tlv-a,w-evaluate-tlu-a,w-evaluate-tgv-a,w-evaluate-tgu-a,w-evaluate-tm-a,w-evaluate-gm-a,w-evaluate-gv-a,w-evaluate-gu-a,w-evaluate-iv-a,w-evaluate-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindEvaluate_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-evaluate-tlv-p,w-evaluate-tlu-p,w-evaluate-tgv-p,w-evaluate-tgu-p,w-evaluate-tm-p,w-evaluate-gm-p,w-evaluate-gv-p,w-evaluate-gu-p,w-evaluate-iv-p,w-evaluate-iu-p,mf,w-evaluate-tlv-b,w-evaluate-tlu-b,w-evaluate-tgv-b,w-evaluate-tgu-b,w-evaluate-tm-b,w-evaluate-gm-b,w-evaluate-gv-b,w-evaluate-gu-b,w-evaluate-iv-b,w-evaluate-iu-b,ml,w-evaluate-tlv-a,w-evaluate-tlu-a,w-evaluate-tgv-a,w-evaluate-tgu-a,w-evaluate-tm-a,w-evaluate-gm-a,w-evaluate-gv-a,w-evaluate-gu-a,w-evaluate-iv-a,w-evaluate-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindEvaluate_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-evaluate-tlv-p,w-evaluate-tlu-p,w-evaluate-tgv-p,w-evaluate-tgu-p,w-evaluate-tm-p,w-evaluate-gm-p,w-evaluate-gv-p,w-evaluate-gu-p,w-evaluate-iv-p,w-evaluate-iu-p,mf,w-evaluate-tlv-b,w-evaluate-tlu-b,w-evaluate-tgv-b,w-evaluate-tgu-b,w-evaluate-tm-b,w-evaluate-gm-b,w-evaluate-gv-b,w-evaluate-gu-b,w-evaluate-iv-b,w-evaluate-iu-b,mf,w-evaluate-tlv-a,w-evaluate-tlu-a,w-evaluate-tgv-a,w-evaluate-tgu-a,w-evaluate-tm-a,w-evaluate-gm-a,w-evaluate-gv-a,w-evaluate-gu-a,w-evaluate-iv-a,w-evaluate-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindEvaluate_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-evaluate-tlv-p,w-evaluate-tlu-p,w-evaluate-tgv-p,w-evaluate-tgu-p,w-evaluate-tm-p,w-evaluate-gm-p,w-evaluate-gv-p,w-evaluate-gu-p,w-evaluate-iv-p,w-evaluate-iu-p,mf,w-evaluate-tlv-b,w-evaluate-tlu-b,w-evaluate-tgv-b,w-evaluate-tgu-b,w-evaluate-tm-b,w-evaluate-gm-b,w-evaluate-gv-b,w-evaluate-gu-b,w-evaluate-iv-b,w-evaluate-iu-b,ml,w-evaluate-tlv-a,w-evaluate-tlu-a,w-evaluate-tgv-a,w-evaluate-tgu-a,w-evaluate-tm-a,w-evaluate-gm-a,w-evaluate-gv-a,w-evaluate-gu-a,w-evaluate-iv-a,w-evaluate-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindEvaluate_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-evaluate-tlv-p,x-evaluate-tlu-p,x-evaluate-tgv-p,x-evaluate-tgu-p,x-evaluate-tm-p,x-evaluate-gm-p,x-evaluate-gv-p,x-evaluate-gu-p,x-evaluate-iv-p,x-evaluate-iu-p,mf,x-evaluate-tlv-b,x-evaluate-tlu-b,x-evaluate-tgv-b,x-evaluate-tgu-b,x-evaluate-tm-b,x-evaluate-gm-b,x-evaluate-gv-b,x-evaluate-gu-b,x-evaluate-iv-b,x-evaluate-iu-b,mf,x-evaluate-tlv-a,x-evaluate-tlu-a,x-evaluate-tgv-a,x-evaluate-tgu-a,x-evaluate-tm-a,x-evaluate-gm-a,x-evaluate-gv-a,x-evaluate-gu-a,x-evaluate-iv-a,x-evaluate-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindEvaluate_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-evaluate-tlv-p,x-evaluate-tlu-p,x-evaluate-tgv-p,x-evaluate-tgu-p,x-evaluate-tm-p,x-evaluate-gm-p,x-evaluate-gv-p,x-evaluate-gu-p,x-evaluate-iv-p,x-evaluate-iu-p,mf,x-evaluate-tlv-b,x-evaluate-tlu-b,x-evaluate-tgv-b,x-evaluate-tgu-b,x-evaluate-tm-b,x-evaluate-gm-b,x-evaluate-gv-b,x-evaluate-gu-b,x-evaluate-iv-b,x-evaluate-iu-b,ml,x-evaluate-tlv-a,x-evaluate-tlu-a,x-evaluate-tgv-a,x-evaluate-tgu-a,x-evaluate-tm-a,x-evaluate-gm-a,x-evaluate-gv-a,x-evaluate-gu-a,x-evaluate-iv-a,x-evaluate-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindEvaluate_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-evaluate-tlv-p,x-evaluate-tlu-p,x-evaluate-tgv-p,x-evaluate-tgu-p,x-evaluate-tm-p,x-evaluate-gm-p,x-evaluate-gv-p,x-evaluate-gu-p,x-evaluate-iv-p,x-evaluate-iu-p,mf,x-evaluate-tlv-b,x-evaluate-tlu-b,x-evaluate-tgv-b,x-evaluate-tgu-b,x-evaluate-tm-b,x-evaluate-gm-b,x-evaluate-gv-b,x-evaluate-gu-b,x-evaluate-iv-b,x-evaluate-iu-b,mf,x-evaluate-tlv-a,x-evaluate-tlu-a,x-evaluate-tgv-a,x-evaluate-tgu-a,x-evaluate-tm-a,x-evaluate-gm-a,x-evaluate-gv-a,x-evaluate-gu-a,x-evaluate-iv-a,x-evaluate-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindEvaluate_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-evaluate-tlv-p,x-evaluate-tlu-p,x-evaluate-tgv-p,x-evaluate-tgu-p,x-evaluate-tm-p,x-evaluate-gm-p,x-evaluate-gv-p,x-evaluate-gu-p,x-evaluate-iv-p,x-evaluate-iu-p,mf,x-evaluate-tlv-b,x-evaluate-tlu-b,x-evaluate-tgv-b,x-evaluate-tgu-b,x-evaluate-tm-b,x-evaluate-gm-b,x-evaluate-gv-b,x-evaluate-gu-b,x-evaluate-iv-b,x-evaluate-iu-b,ml,x-evaluate-tlv-a,x-evaluate-tlu-a,x-evaluate-tgv-a,x-evaluate-tgu-a,x-evaluate-tm-a,x-evaluate-gm-a,x-evaluate-gv-a,x-evaluate-gu-a,x-evaluate-iv-a,x-evaluate-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRecRef_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-recref-tlv-p,w-recref-tlu-p,w-recref-tgv-p,w-recref-tgu-p,w-recref-tm-p,w-recref-gm-p,w-recref-gv-p,w-recref-gu-p,w-recref-iv-p,w-recref-iu-p,mf,w-recref-tlv-b,w-recref-tlu-b,w-recref-tgv-b,w-recref-tgu-b,w-recref-tm-b,w-recref-gm-b,w-recref-gv-b,w-recref-gu-b,w-recref-iv-b,w-recref-iu-b,mf,w-recref-tlv-a,w-recref-tlu-a,w-recref-tgv-a,w-recref-tgu-a,w-recref-tm-a,w-recref-gm-a,w-recref-gv-a,w-recref-gu-a,w-recref-iv-a,w-recref-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRecRef_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-recref-tlv-p,w-recref-tlu-p,w-recref-tgv-p,w-recref-tgu-p,w-recref-tm-p,w-recref-gm-p,w-recref-gv-p,w-recref-gu-p,w-recref-iv-p,w-recref-iu-p,mf,w-recref-tlv-b,w-recref-tlu-b,w-recref-tgv-b,w-recref-tgu-b,w-recref-tm-b,w-recref-gm-b,w-recref-gv-b,w-recref-gu-b,w-recref-iv-b,w-recref-iu-b,ml,w-recref-tlv-a,w-recref-tlu-a,w-recref-tgv-a,w-recref-tgu-a,w-recref-tm-a,w-recref-gm-a,w-recref-gv-a,w-recref-gu-a,w-recref-iv-a,w-recref-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRecRef_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-recref-tlv-p,w-recref-tlu-p,w-recref-tgv-p,w-recref-tgu-p,w-recref-tm-p,w-recref-gm-p,w-recref-gv-p,w-recref-gu-p,w-recref-iv-p,w-recref-iu-p,mf,w-recref-tlv-b,w-recref-tlu-b,w-recref-tgv-b,w-recref-tgu-b,w-recref-tm-b,w-recref-gm-b,w-recref-gv-b,w-recref-gu-b,w-recref-iv-b,w-recref-iu-b,mf,w-recref-tlv-a,w-recref-tlu-a,w-recref-tgv-a,w-recref-tgu-a,w-recref-tm-a,w-recref-gm-a,w-recref-gv-a,w-recref-gu-a,w-recref-iv-a,w-recref-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRecRef_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-recref-tlv-p,w-recref-tlu-p,w-recref-tgv-p,w-recref-tgu-p,w-recref-tm-p,w-recref-gm-p,w-recref-gv-p,w-recref-gu-p,w-recref-iv-p,w-recref-iu-p,mf,w-recref-tlv-b,w-recref-tlu-b,w-recref-tgv-b,w-recref-tgu-b,w-recref-tm-b,w-recref-gm-b,w-recref-gv-b,w-recref-gu-b,w-recref-iv-b,w-recref-iu-b,ml,w-recref-tlv-a,w-recref-tlu-a,w-recref-tgv-a,w-recref-tgu-a,w-recref-tm-a,w-recref-gm-a,w-recref-gv-a,w-recref-gu-a,w-recref-iv-a,w-recref-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRecRef_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-recref-tlv-p,x-recref-tlu-p,x-recref-tgv-p,x-recref-tgu-p,x-recref-tm-p,x-recref-gm-p,x-recref-gv-p,x-recref-gu-p,x-recref-iv-p,x-recref-iu-p,mf,x-recref-tlv-b,x-recref-tlu-b,x-recref-tgv-b,x-recref-tgu-b,x-recref-tm-b,x-recref-gm-b,x-recref-gv-b,x-recref-gu-b,x-recref-iv-b,x-recref-iu-b,mf,x-recref-tlv-a,x-recref-tlu-a,x-recref-tgv-a,x-recref-tgu-a,x-recref-tm-a,x-recref-gm-a,x-recref-gv-a,x-recref-gu-a,x-recref-iv-a,x-recref-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRecRef_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-recref-tlv-p,x-recref-tlu-p,x-recref-tgv-p,x-recref-tgu-p,x-recref-tm-p,x-recref-gm-p,x-recref-gv-p,x-recref-gu-p,x-recref-iv-p,x-recref-iu-p,mf,x-recref-tlv-b,x-recref-tlu-b,x-recref-tgv-b,x-recref-tgu-b,x-recref-tm-b,x-recref-gm-b,x-recref-gv-b,x-recref-gu-b,x-recref-iv-b,x-recref-iu-b,ml,x-recref-tlv-a,x-recref-tlu-a,x-recref-tgv-a,x-recref-tgu-a,x-recref-tm-a,x-recref-gm-a,x-recref-gv-a,x-recref-gu-a,x-recref-iv-a,x-recref-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRecRef_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-recref-tlv-p,x-recref-tlu-p,x-recref-tgv-p,x-recref-tgu-p,x-recref-tm-p,x-recref-gm-p,x-recref-gv-p,x-recref-gu-p,x-recref-iv-p,x-recref-iu-p,mf,x-recref-tlv-b,x-recref-tlu-b,x-recref-tgv-b,x-recref-tgu-b,x-recref-tm-b,x-recref-gm-b,x-recref-gv-b,x-recref-gu-b,x-recref-iv-b,x-recref-iu-b,mf,x-recref-tlv-a,x-recref-tlu-a,x-recref-tgv-a,x-recref-tgu-a,x-recref-tm-a,x-recref-gm-a,x-recref-gv-a,x-recref-gu-a,x-recref-iv-a,x-recref-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindRecRef_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-recref-tlv-p,x-recref-tlu-p,x-recref-tgv-p,x-recref-tgu-p,x-recref-tm-p,x-recref-gm-p,x-recref-gv-p,x-recref-gu-p,x-recref-iv-p,x-recref-iu-p,mf,x-recref-tlv-b,x-recref-tlu-b,x-recref-tgv-b,x-recref-tgu-b,x-recref-tm-b,x-recref-gm-b,x-recref-gv-b,x-recref-gu-b,x-recref-iv-b,x-recref-iu-b,ml,x-recref-tlv-a,x-recref-tlu-a,x-recref-tgv-a,x-recref-tgu-a,x-recref-tm-a,x-recref-gm-a,x-recref-gv-a,x-recref-gu-a,x-recref-iv-a,x-recref-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindTransfer_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-transfer-tlv-p,w-transfer-tlu-p,w-transfer-tgv-p,w-transfer-tgu-p,w-transfer-tm-p,w-transfer-gm-p,w-transfer-gv-p,w-transfer-gu-p,w-transfer-iv-p,w-transfer-iu-p,mf,w-transfer-tlv-b,w-transfer-tlu-b,w-transfer-tgv-b,w-transfer-tgu-b,w-transfer-tm-b,w-transfer-gm-b,w-transfer-gv-b,w-transfer-gu-b,w-transfer-iv-b,w-transfer-iu-b,mf,w-transfer-tlv-a,w-transfer-tlu-a,w-transfer-tgv-a,w-transfer-tgu-a,w-transfer-tm-a,w-transfer-gm-a,w-transfer-gv-a,w-transfer-gu-a,w-transfer-iv-a,w-transfer-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindTransfer_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-transfer-tlv-p,w-transfer-tlu-p,w-transfer-tgv-p,w-transfer-tgu-p,w-transfer-tm-p,w-transfer-gm-p,w-transfer-gv-p,w-transfer-gu-p,w-transfer-iv-p,w-transfer-iu-p,mf,w-transfer-tlv-b,w-transfer-tlu-b,w-transfer-tgv-b,w-transfer-tgu-b,w-transfer-tm-b,w-transfer-gm-b,w-transfer-gv-b,w-transfer-gu-b,w-transfer-iv-b,w-transfer-iu-b,ml,w-transfer-tlv-a,w-transfer-tlu-a,w-transfer-tgv-a,w-transfer-tgu-a,w-transfer-tm-a,w-transfer-gm-a,w-transfer-gv-a,w-transfer-gu-a,w-transfer-iv-a,w-transfer-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindTransfer_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-transfer-tlv-p,w-transfer-tlu-p,w-transfer-tgv-p,w-transfer-tgu-p,w-transfer-tm-p,w-transfer-gm-p,w-transfer-gv-p,w-transfer-gu-p,w-transfer-iv-p,w-transfer-iu-p,mf,w-transfer-tlv-b,w-transfer-tlu-b,w-transfer-tgv-b,w-transfer-tgu-b,w-transfer-tm-b,w-transfer-gm-b,w-transfer-gv-b,w-transfer-gu-b,w-transfer-iv-b,w-transfer-iu-b,mf,w-transfer-tlv-a,w-transfer-tlu-a,w-transfer-tgv-a,w-transfer-tgu-a,w-transfer-tm-a,w-transfer-gm-a,w-transfer-gv-a,w-transfer-gu-a,w-transfer-iv-a,w-transfer-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindTransfer_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-transfer-tlv-p,w-transfer-tlu-p,w-transfer-tgv-p,w-transfer-tgu-p,w-transfer-tm-p,w-transfer-gm-p,w-transfer-gv-p,w-transfer-gu-p,w-transfer-iv-p,w-transfer-iu-p,mf,w-transfer-tlv-b,w-transfer-tlu-b,w-transfer-tgv-b,w-transfer-tgu-b,w-transfer-tm-b,w-transfer-gm-b,w-transfer-gv-b,w-transfer-gu-b,w-transfer-iv-b,w-transfer-iu-b,ml,w-transfer-tlv-a,w-transfer-tlu-a,w-transfer-tgv-a,w-transfer-tgu-a,w-transfer-tm-a,w-transfer-gm-a,w-transfer-gv-a,w-transfer-gu-a,w-transfer-iv-a,w-transfer-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindTransfer_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-transfer-tlv-p,x-transfer-tlu-p,x-transfer-tgv-p,x-transfer-tgu-p,x-transfer-tm-p,x-transfer-gm-p,x-transfer-gv-p,x-transfer-gu-p,x-transfer-iv-p,x-transfer-iu-p,mf,x-transfer-tlv-b,x-transfer-tlu-b,x-transfer-tgv-b,x-transfer-tgu-b,x-transfer-tm-b,x-transfer-gm-b,x-transfer-gv-b,x-transfer-gu-b,x-transfer-iv-b,x-transfer-iu-b,mf,x-transfer-tlv-a,x-transfer-tlu-a,x-transfer-tgv-a,x-transfer-tgu-a,x-transfer-tm-a,x-transfer-gm-a,x-transfer-gv-a,x-transfer-gu-a,x-transfer-iv-a,x-transfer-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindTransfer_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-transfer-tlv-p,x-transfer-tlu-p,x-transfer-tgv-p,x-transfer-tgu-p,x-transfer-tm-p,x-transfer-gm-p,x-transfer-gv-p,x-transfer-gu-p,x-transfer-iv-p,x-transfer-iu-p,mf,x-transfer-tlv-b,x-transfer-tlu-b,x-transfer-tgv-b,x-transfer-tgu-b,x-transfer-tm-b,x-transfer-gm-b,x-transfer-gv-b,x-transfer-gu-b,x-transfer-iv-b,x-transfer-iu-b,ml,x-transfer-tlv-a,x-transfer-tlu-a,x-transfer-tgv-a,x-transfer-tgu-a,x-transfer-tm-a,x-transfer-gm-a,x-transfer-gv-a,x-transfer-gu-a,x-transfer-iv-a,x-transfer-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindTransfer_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-transfer-tlv-p,x-transfer-tlu-p,x-transfer-tgv-p,x-transfer-tgu-p,x-transfer-tm-p,x-transfer-gm-p,x-transfer-gv-p,x-transfer-gu-p,x-transfer-iv-p,x-transfer-iu-p,mf,x-transfer-tlv-b,x-transfer-tlu-b,x-transfer-tgv-b,x-transfer-tgu-b,x-transfer-tm-b,x-transfer-gm-b,x-transfer-gv-b,x-transfer-gu-b,x-transfer-iv-b,x-transfer-iu-b,mf,x-transfer-tlv-a,x-transfer-tlu-a,x-transfer-tgv-a,x-transfer-tgu-a,x-transfer-tm-a,x-transfer-gm-a,x-transfer-gv-a,x-transfer-gu-a,x-transfer-iv-a,x-transfer-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindTransfer_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-transfer-tlv-p,x-transfer-tlu-p,x-transfer-tgv-p,x-transfer-tgu-p,x-transfer-tm-p,x-transfer-gm-p,x-transfer-gv-p,x-transfer-gu-p,x-transfer-iv-p,x-transfer-iu-p,mf,x-transfer-tlv-b,x-transfer-tlu-b,x-transfer-tgv-b,x-transfer-tgu-b,x-transfer-tm-b,x-transfer-gm-b,x-transfer-gv-b,x-transfer-gu-b,x-transfer-iv-b,x-transfer-iu-b,ml,x-transfer-tlv-a,x-transfer-tlu-a,x-transfer-tgv-a,x-transfer-tgu-a,x-transfer-tm-a,x-transfer-gm-a,x-transfer-gv-a,x-transfer-gu-a,x-transfer-iv-a,x-transfer-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindClearInit_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-clearinit-tlv-p,w-clearinit-tlu-p,w-clearinit-tgv-p,w-clearinit-tgu-p,w-clearinit-tm-p,w-clearinit-gm-p,w-clearinit-gv-p,w-clearinit-gu-p,w-clearinit-iv-p,w-clearinit-iu-p,mf,w-clearinit-tlv-b,w-clearinit-tlu-b,w-clearinit-tgv-b,w-clearinit-tgu-b,w-clearinit-tm-b,w-clearinit-gm-b,w-clearinit-gv-b,w-clearinit-gu-b,w-clearinit-iv-b,w-clearinit-iu-b,mf,w-clearinit-tlv-a,w-clearinit-tlu-a,w-clearinit-tgv-a,w-clearinit-tgu-a,w-clearinit-tm-a,w-clearinit-gm-a,w-clearinit-gv-a,w-clearinit-gu-a,w-clearinit-iv-a,w-clearinit-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindClearInit_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,w-clearinit-tlv-p,w-clearinit-tlu-p,w-clearinit-tgv-p,w-clearinit-tgu-p,w-clearinit-tm-p,w-clearinit-gm-p,w-clearinit-gv-p,w-clearinit-gu-p,w-clearinit-iv-p,w-clearinit-iu-p,mf,w-clearinit-tlv-b,w-clearinit-tlu-b,w-clearinit-tgv-b,w-clearinit-tgu-b,w-clearinit-tm-b,w-clearinit-gm-b,w-clearinit-gv-b,w-clearinit-gu-b,w-clearinit-iv-b,w-clearinit-iu-b,ml,w-clearinit-tlv-a,w-clearinit-tlu-a,w-clearinit-tgv-a,w-clearinit-tgu-a,w-clearinit-tm-a,w-clearinit-gm-a,w-clearinit-gv-a,w-clearinit-gu-a,w-clearinit-iv-a,w-clearinit-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindClearInit_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-clearinit-tlv-p,w-clearinit-tlu-p,w-clearinit-tgv-p,w-clearinit-tgu-p,w-clearinit-tm-p,w-clearinit-gm-p,w-clearinit-gv-p,w-clearinit-gu-p,w-clearinit-iv-p,w-clearinit-iu-p,mf,w-clearinit-tlv-b,w-clearinit-tlu-b,w-clearinit-tgv-b,w-clearinit-tgu-b,w-clearinit-tm-b,w-clearinit-gm-b,w-clearinit-gv-b,w-clearinit-gu-b,w-clearinit-iv-b,w-clearinit-iu-b,mf,w-clearinit-tlv-a,w-clearinit-tlu-a,w-clearinit-tgv-a,w-clearinit-tgu-a,w-clearinit-tm-a,w-clearinit-gm-a,w-clearinit-gv-a,w-clearinit-gu-a,w-clearinit-iv-a,w-clearinit-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindClearInit_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'w-clearinit-tlv-p,w-clearinit-tlu-p,w-clearinit-tgv-p,w-clearinit-tgu-p,w-clearinit-tm-p,w-clearinit-gm-p,w-clearinit-gv-p,w-clearinit-gu-p,w-clearinit-iv-p,w-clearinit-iu-p,mf,w-clearinit-tlv-b,w-clearinit-tlu-b,w-clearinit-tgv-b,w-clearinit-tgu-b,w-clearinit-tm-b,w-clearinit-gm-b,w-clearinit-gv-b,w-clearinit-gu-b,w-clearinit-iv-b,w-clearinit-iu-b,ml,w-clearinit-tlv-a,w-clearinit-tlu-a,w-clearinit-tgv-a,w-clearinit-tgu-a,w-clearinit-tm-a,w-clearinit-gm-a,w-clearinit-gv-a,w-clearinit-gu-a,w-clearinit-iv-a,w-clearinit-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindClearInit_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-clearinit-tlv-p,x-clearinit-tlu-p,x-clearinit-tgv-p,x-clearinit-tgu-p,x-clearinit-tm-p,x-clearinit-gm-p,x-clearinit-gv-p,x-clearinit-gu-p,x-clearinit-iv-p,x-clearinit-iu-p,mf,x-clearinit-tlv-b,x-clearinit-tlu-b,x-clearinit-tgv-b,x-clearinit-tgu-b,x-clearinit-tm-b,x-clearinit-gm-b,x-clearinit-gv-b,x-clearinit-gu-b,x-clearinit-iv-b,x-clearinit-iu-b,mf,x-clearinit-tlv-a,x-clearinit-tlu-a,x-clearinit-tgv-a,x-clearinit-tgu-a,x-clearinit-tm-a,x-clearinit-gm-a,x-clearinit-gv-a,x-clearinit-gu-a,x-clearinit-iv-a,x-clearinit-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindClearInit_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,x-clearinit-tlv-p,x-clearinit-tlu-p,x-clearinit-tgv-p,x-clearinit-tgu-p,x-clearinit-tm-p,x-clearinit-gm-p,x-clearinit-gv-p,x-clearinit-gu-p,x-clearinit-iv-p,x-clearinit-iu-p,mf,x-clearinit-tlv-b,x-clearinit-tlu-b,x-clearinit-tgv-b,x-clearinit-tgu-b,x-clearinit-tm-b,x-clearinit-gm-b,x-clearinit-gv-b,x-clearinit-gu-b,x-clearinit-iv-b,x-clearinit-iu-b,ml,x-clearinit-tlv-a,x-clearinit-tlu-a,x-clearinit-tgv-a,x-clearinit-tgu-a,x-clearinit-tm-a,x-clearinit-gm-a,x-clearinit-gv-a,x-clearinit-gu-a,x-clearinit-iv-a,x-clearinit-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindClearInit_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-clearinit-tlv-p,x-clearinit-tlu-p,x-clearinit-tgv-p,x-clearinit-tgu-p,x-clearinit-tm-p,x-clearinit-gm-p,x-clearinit-gv-p,x-clearinit-gu-p,x-clearinit-iv-p,x-clearinit-iu-p,mf,x-clearinit-tlv-b,x-clearinit-tlu-b,x-clearinit-tgv-b,x-clearinit-tgu-b,x-clearinit-tm-b,x-clearinit-gm-b,x-clearinit-gv-b,x-clearinit-gu-b,x-clearinit-iv-b,x-clearinit-iu-b,mf,x-clearinit-tlv-a,x-clearinit-tlu-a,x-clearinit-tgv-a,x-clearinit-tgu-a,x-clearinit-tm-a,x-clearinit-gm-a,x-clearinit-gv-a,x-clearinit-gu-a,x-clearinit-iv-a,x-clearinit-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_KindClearInit_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'x-clearinit-tlv-p,x-clearinit-tlu-p,x-clearinit-tgv-p,x-clearinit-tgu-p,x-clearinit-tm-p,x-clearinit-gm-p,x-clearinit-gv-p,x-clearinit-gu-p,x-clearinit-iv-p,x-clearinit-iu-p,mf,x-clearinit-tlv-b,x-clearinit-tlu-b,x-clearinit-tgv-b,x-clearinit-tgu-b,x-clearinit-tm-b,x-clearinit-gm-b,x-clearinit-gv-b,x-clearinit-gu-b,x-clearinit-iv-b,x-clearinit-iu-b,ml,x-clearinit-tlv-a,x-clearinit-tlu-a,x-clearinit-tgv-a,x-clearinit-tgu-a,x-clearinit-tm-a,x-clearinit-gm-a,x-clearinit-gv-a,x-clearinit-gu-a,x-clearinit-iv-a,x-clearinit-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Order_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Order', 'startx,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Order_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Order', 'startx,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Order_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Order', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Order_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Order', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Order_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Order', 'startx,all-x-p,mf,all-x-b,mf,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Order_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Order', 'startx,all-x-p,mf,all-x-b,ml,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Order_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Order', 'all-x-p,mf,all-x-b,mf,all-x-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Order_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Order', 'all-x-p,mf,all-x-b,ml,all-x-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=Yes;text=;code=;after v=145 u=97;');
        Observer.Expect('caller rows', 'after v=145 u=97');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=145 u=97 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Invoice_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Invoice_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Invoice_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Invoice_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Invoice_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,all-x-p,mf,all-x-b,mf,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Invoice_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'startx,all-x-p,mf,all-x-b,ml,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Invoice_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'all-x-p,mf,all-x-b,mf,all-x-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_Invoice_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'Invoice', 'all-x-p,mf,all-x-b,ml,all-x-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;after v=145 u=97;');
        Observer.Expect('caller rows', 'after v=145 u=97');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=145 u=97 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_CreditMemo_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'CreditMemo', 'startx,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_CreditMemo_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'CreditMemo', 'startx,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_CreditMemo_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'CreditMemo', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_CreditMemo_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'CreditMemo', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_CreditMemo_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'CreditMemo', 'startx,all-x-p,mf,all-x-b,mf,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_CreditMemo_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'CreditMemo', 'startx,all-x-p,mf,all-x-b,ml,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_CreditMemo_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'CreditMemo', 'all-x-p,mf,all-x-b,mf,all-x-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_CreditMemo_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'CreditMemo', 'all-x-p,mf,all-x-b,ml,all-x-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=Yes;text=;code=;after v=145 u=97;');
        Observer.Expect('caller rows', 'after v=145 u=97');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=145 u=97 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_ReturnOrder_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'ReturnOrder', 'startx,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_ReturnOrder_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'ReturnOrder', 'startx,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_ReturnOrder_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'ReturnOrder', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_ReturnOrder_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'ReturnOrder', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=Yes;text=;code=;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_ReturnOrder_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'ReturnOrder', 'startx,all-x-p,mf,all-x-b,mf,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_ReturnOrder_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'ReturnOrder', 'startx,all-x-p,mf,all-x-b,ml,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=No;text=inner failed;code=Dialog;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_ReturnOrder_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'ReturnOrder', 'all-x-p,mf,all-x-b,mf,all-x-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Preview_ReturnOrder_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Preview', 'ReturnOrder', 'all-x-p,mf,all-x-b,ml,all-x-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=Yes;text=;code=;after v=145 u=97;');
        Observer.Expect('caller rows', 'after v=145 u=97');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=145 u=97 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalV_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tlv-p,w-assigntemp-tlv-p,w-round-tlv-p,w-varwriteback-tlv-p,w-evaluate-tlv-p,w-recref-tlv-p,w-transfer-tlv-p,w-clearinit-tlv-p,mf,w-assign-tlv-b,w-assigntemp-tlv-b,w-round-tlv-b,w-varwriteback-tlv-b,w-evaluate-tlv-b,w-recref-tlv-b,w-transfer-tlv-b,w-clearinit-tlv-b,mf,w-assign-tlv-a,w-assigntemp-tlv-a,w-round-tlv-a,w-varwriteback-tlv-a,w-evaluate-tlv-a,w-recref-tlv-a,w-transfer-tlv-a,w-clearinit-tlv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlv-p:r=tap rt=No ta=1;round-tlv-p:line=3.33 total=10/2 saved=10;varwriteback-tlv-p:r=wbp/11;evaluate-tlv-p:r=7/evp/12/3 ok=No;recref-tlv-p:open=v1 set=rrp;transfer-tlv-p:r=1/u1/20;clearinit-tlv-p:clear=0//[] init=1//0;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlv-b:r=tab rt=No ta=1;round-tlv-b:line=3.33 total=10/2 saved=10;varwriteback-tlv-b:r=wbb/11;evaluate-tlv-b:r=7/evb/12/3 ok=No;recref-tlv-b:open=v1 set=rrb;transfer-tlv-b:r=1/u1/20;clearinit-tlv-b:clear=0//[] init=1//0;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlv-a:r=taa rt=No ta=1;round-tlv-a:line=3.33 total=10/2 saved=10;varwriteback-tlv-a:r=wba/11;evaluate-tlv-a:r=7/eva/12/3 ok=No;recref-tlv-a:open=v1 set=rra;transfer-tlv-a:r=1/u1/20;clearinit-tlv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalV_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tlv-p,w-assigntemp-tlv-p,w-round-tlv-p,w-varwriteback-tlv-p,w-evaluate-tlv-p,w-recref-tlv-p,w-transfer-tlv-p,w-clearinit-tlv-p,mf,w-assign-tlv-b,w-assigntemp-tlv-b,w-round-tlv-b,w-varwriteback-tlv-b,w-evaluate-tlv-b,w-recref-tlv-b,w-transfer-tlv-b,w-clearinit-tlv-b,ml,w-assign-tlv-a,w-assigntemp-tlv-a,w-round-tlv-a,w-varwriteback-tlv-a,w-evaluate-tlv-a,w-recref-tlv-a,w-transfer-tlv-a,w-clearinit-tlv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlv-p:r=tap rt=No ta=1;round-tlv-p:line=3.33 total=10/2 saved=10;varwriteback-tlv-p:r=wbp/11;evaluate-tlv-p:r=7/evp/12/3 ok=No;recref-tlv-p:open=v1 set=rrp;transfer-tlv-p:r=1/u1/20;clearinit-tlv-p:clear=0//[] init=1//0;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlv-b:r=tab rt=No ta=1;round-tlv-b:line=3.33 total=10/2 saved=10;varwriteback-tlv-b:r=wbb/11;evaluate-tlv-b:r=7/evb/12/3 ok=No;recref-tlv-b:open=v1 set=rrb;transfer-tlv-b:r=1/u1/20;clearinit-tlv-b:clear=0//[] init=1//0;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlv-a:r=taa rt=No ta=1;round-tlv-a:line=3.33 total=10/2 saved=10;varwriteback-tlv-a:r=wba/11;evaluate-tlv-a:r=7/eva/12/3 ok=No;recref-tlv-a:open=v1 set=rra;transfer-tlv-a:r=1/u1/20;clearinit-tlv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalV_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tlv-p,w-assigntemp-tlv-p,w-round-tlv-p,w-varwriteback-tlv-p,w-evaluate-tlv-p,w-recref-tlv-p,w-transfer-tlv-p,w-clearinit-tlv-p,mf,w-assign-tlv-b,w-assigntemp-tlv-b,w-round-tlv-b,w-varwriteback-tlv-b,w-evaluate-tlv-b,w-recref-tlv-b,w-transfer-tlv-b,w-clearinit-tlv-b,mf,w-assign-tlv-a,w-assigntemp-tlv-a,w-round-tlv-a,w-varwriteback-tlv-a,w-evaluate-tlv-a,w-recref-tlv-a,w-transfer-tlv-a,w-clearinit-tlv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlv-p:r=tap rt=No ta=1;round-tlv-p:line=3.33 total=10/2 saved=10;varwriteback-tlv-p:r=wbp/11;evaluate-tlv-p:r=7/evp/12/3 ok=No;recref-tlv-p:open=v1 set=rrp;transfer-tlv-p:r=1/u1/20;clearinit-tlv-p:clear=0//[] init=1//0;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlv-b:r=tab rt=No ta=1;round-tlv-b:line=3.33 total=10/2 saved=10;varwriteback-tlv-b:r=wbb/11;evaluate-tlv-b:r=7/evb/12/3 ok=No;recref-tlv-b:open=v1 set=rrb;transfer-tlv-b:r=1/u1/20;clearinit-tlv-b:clear=0//[] init=1//0;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlv-a:r=taa rt=No ta=1;round-tlv-a:line=3.33 total=10/2 saved=10;varwriteback-tlv-a:r=wba/11;evaluate-tlv-a:r=7/eva/12/3 ok=No;recref-tlv-a:open=v1 set=rra;transfer-tlv-a:r=1/u1/20;clearinit-tlv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalV_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tlv-p,w-assigntemp-tlv-p,w-round-tlv-p,w-varwriteback-tlv-p,w-evaluate-tlv-p,w-recref-tlv-p,w-transfer-tlv-p,w-clearinit-tlv-p,mf,w-assign-tlv-b,w-assigntemp-tlv-b,w-round-tlv-b,w-varwriteback-tlv-b,w-evaluate-tlv-b,w-recref-tlv-b,w-transfer-tlv-b,w-clearinit-tlv-b,ml,w-assign-tlv-a,w-assigntemp-tlv-a,w-round-tlv-a,w-varwriteback-tlv-a,w-evaluate-tlv-a,w-recref-tlv-a,w-transfer-tlv-a,w-clearinit-tlv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlv-p:r=tap rt=No ta=1;round-tlv-p:line=3.33 total=10/2 saved=10;varwriteback-tlv-p:r=wbp/11;evaluate-tlv-p:r=7/evp/12/3 ok=No;recref-tlv-p:open=v1 set=rrp;transfer-tlv-p:r=1/u1/20;clearinit-tlv-p:clear=0//[] init=1//0;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlv-b:r=tab rt=No ta=1;round-tlv-b:line=3.33 total=10/2 saved=10;varwriteback-tlv-b:r=wbb/11;evaluate-tlv-b:r=7/evb/12/3 ok=No;recref-tlv-b:open=v1 set=rrb;transfer-tlv-b:r=1/u1/20;clearinit-tlv-b:clear=0//[] init=1//0;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlv-a:r=taa rt=No ta=1;round-tlv-a:line=3.33 total=10/2 saved=10;varwriteback-tlv-a:r=wba/11;evaluate-tlv-a:r=7/eva/12/3 ok=No;recref-tlv-a:open=v1 set=rra;transfer-tlv-a:r=1/u1/20;clearinit-tlv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalV_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tlv-p,x-assigntemp-tlv-p,x-round-tlv-p,x-varwriteback-tlv-p,x-evaluate-tlv-p,x-recref-tlv-p,x-transfer-tlv-p,x-clearinit-tlv-p,mf,x-assign-tlv-b,x-assigntemp-tlv-b,x-round-tlv-b,x-varwriteback-tlv-b,x-evaluate-tlv-b,x-recref-tlv-b,x-transfer-tlv-b,x-clearinit-tlv-b,mf,x-assign-tlv-a,x-assigntemp-tlv-a,x-round-tlv-a,x-varwriteback-tlv-a,x-evaluate-tlv-a,x-recref-tlv-a,x-transfer-tlv-a,x-clearinit-tlv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1111/11;assigntemp-tlv-p:r=tap rt=No ta=1 db=1121/11;round-tlv-p:line=3.33 total=10/2 saved=10 db=1131/11;varwriteback-tlv-p:r=wbp/11 db=1141/12;evaluate-tlv-p:r=7/evp/12/3 ok=No db=1151/13;recref-tlv-p:open=v1 set=rrp db=1161/11;transfer-tlv-p:r=1/u1/20 db=1171/21;clearinit-tlv-p:clear=0//[] init=1//0 db=1181/1;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1112/11;assigntemp-tlv-b:r=tab rt=No ta=1 db=1122/11;round-tlv-b:line=3.33 total=10/2 saved=10 db=1132/11;varwriteback-tlv-b:r=wbb/11 db=1142/12;evaluate-tlv-b:r=7/evb/12/3 ok=No db=1152/13;recref-tlv-b:open=v1 set=rrb db=1162/11;transfer-tlv-b:r=1/u1/20 db=1172/21;clearinit-tlv-b:clear=0//[] init=1//0 db=1182/1;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1113/11;assigntemp-tlv-a:r=taa rt=No ta=1 db=1123/11;round-tlv-a:line=3.33 total=10/2 saved=10 db=1133/11;varwriteback-tlv-a:r=wba/11 db=1143/12;evaluate-tlv-a:r=7/eva/12/3 ok=No db=1153/13;recref-tlv-a:open=v1 set=rra db=1163/11;transfer-tlv-a:r=1/u1/20 db=1173/21;clearinit-tlv-a:clear=0//[] init=1//0 db=1183/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalV_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tlv-p,x-assigntemp-tlv-p,x-round-tlv-p,x-varwriteback-tlv-p,x-evaluate-tlv-p,x-recref-tlv-p,x-transfer-tlv-p,x-clearinit-tlv-p,mf,x-assign-tlv-b,x-assigntemp-tlv-b,x-round-tlv-b,x-varwriteback-tlv-b,x-evaluate-tlv-b,x-recref-tlv-b,x-transfer-tlv-b,x-clearinit-tlv-b,ml,x-assign-tlv-a,x-assigntemp-tlv-a,x-round-tlv-a,x-varwriteback-tlv-a,x-evaluate-tlv-a,x-recref-tlv-a,x-transfer-tlv-a,x-clearinit-tlv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1111/11;assigntemp-tlv-p:r=tap rt=No ta=1 db=1121/11;round-tlv-p:line=3.33 total=10/2 saved=10 db=1131/11;varwriteback-tlv-p:r=wbp/11 db=1141/12;evaluate-tlv-p:r=7/evp/12/3 ok=No db=1151/13;recref-tlv-p:open=v1 set=rrp db=1161/11;transfer-tlv-p:r=1/u1/20 db=1171/21;clearinit-tlv-p:clear=0//[] init=1//0 db=1181/1;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1112/11;assigntemp-tlv-b:r=tab rt=No ta=1 db=1122/11;round-tlv-b:line=3.33 total=10/2 saved=10 db=1132/11;varwriteback-tlv-b:r=wbb/11 db=1142/12;evaluate-tlv-b:r=7/evb/12/3 ok=No db=1152/13;recref-tlv-b:open=v1 set=rrb db=1162/11;transfer-tlv-b:r=1/u1/20 db=1172/21;clearinit-tlv-b:clear=0//[] init=1//0 db=1182/1;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1113/11;assigntemp-tlv-a:r=taa rt=No ta=1 db=1123/11;round-tlv-a:line=3.33 total=10/2 saved=10 db=1133/11;varwriteback-tlv-a:r=wba/11 db=1143/12;evaluate-tlv-a:r=7/eva/12/3 ok=No db=1153/13;recref-tlv-a:open=v1 set=rra db=1163/11;transfer-tlv-a:r=1/u1/20 db=1173/21;clearinit-tlv-a:clear=0//[] init=1//0 db=1183/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalV_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tlv-p,x-assigntemp-tlv-p,x-round-tlv-p,x-varwriteback-tlv-p,x-evaluate-tlv-p,x-recref-tlv-p,x-transfer-tlv-p,x-clearinit-tlv-p,mf,x-assign-tlv-b,x-assigntemp-tlv-b,x-round-tlv-b,x-varwriteback-tlv-b,x-evaluate-tlv-b,x-recref-tlv-b,x-transfer-tlv-b,x-clearinit-tlv-b,mf,x-assign-tlv-a,x-assigntemp-tlv-a,x-round-tlv-a,x-varwriteback-tlv-a,x-evaluate-tlv-a,x-recref-tlv-a,x-transfer-tlv-a,x-clearinit-tlv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1111/11;assigntemp-tlv-p:r=tap rt=No ta=1 db=1121/11;round-tlv-p:line=3.33 total=10/2 saved=10 db=1131/11;varwriteback-tlv-p:r=wbp/11 db=1141/12;evaluate-tlv-p:r=7/evp/12/3 ok=No db=1151/13;recref-tlv-p:open=v1 set=rrp db=1161/11;transfer-tlv-p:r=1/u1/20 db=1171/21;clearinit-tlv-p:clear=0//[] init=1//0 db=1181/1;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1112/11;assigntemp-tlv-b:r=tab rt=No ta=1 db=1122/11;round-tlv-b:line=3.33 total=10/2 saved=10 db=1132/11;varwriteback-tlv-b:r=wbb/11 db=1142/12;evaluate-tlv-b:r=7/evb/12/3 ok=No db=1152/13;recref-tlv-b:open=v1 set=rrb db=1162/11;transfer-tlv-b:r=1/u1/20 db=1172/21;clearinit-tlv-b:clear=0//[] init=1//0 db=1182/1;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1113/11;assigntemp-tlv-a:r=taa rt=No ta=1 db=1123/11;round-tlv-a:line=3.33 total=10/2 saved=10 db=1133/11;varwriteback-tlv-a:r=wba/11 db=1143/12;evaluate-tlv-a:r=7/eva/12/3 ok=No db=1153/13;recref-tlv-a:open=v1 set=rra db=1163/11;transfer-tlv-a:r=1/u1/20 db=1173/21;clearinit-tlv-a:clear=0//[] init=1//0 db=1183/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalV_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tlv-p,x-assigntemp-tlv-p,x-round-tlv-p,x-varwriteback-tlv-p,x-evaluate-tlv-p,x-recref-tlv-p,x-transfer-tlv-p,x-clearinit-tlv-p,mf,x-assign-tlv-b,x-assigntemp-tlv-b,x-round-tlv-b,x-varwriteback-tlv-b,x-evaluate-tlv-b,x-recref-tlv-b,x-transfer-tlv-b,x-clearinit-tlv-b,ml,x-assign-tlv-a,x-assigntemp-tlv-a,x-round-tlv-a,x-varwriteback-tlv-a,x-evaluate-tlv-a,x-recref-tlv-a,x-transfer-tlv-a,x-clearinit-tlv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=25 u=1;');
        Observer.Expect('write log', 'assign-tlv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1111/11;assigntemp-tlv-p:r=tap rt=No ta=1 db=1121/11;round-tlv-p:line=3.33 total=10/2 saved=10 db=1131/11;varwriteback-tlv-p:r=wbp/11 db=1141/12;evaluate-tlv-p:r=7/evp/12/3 ok=No db=1151/13;recref-tlv-p:open=v1 set=rrp db=1161/11;transfer-tlv-p:r=1/u1/20 db=1171/21;clearinit-tlv-p:clear=0//[] init=1//0 db=1181/1;assign-tlv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1112/11;assigntemp-tlv-b:r=tab rt=No ta=1 db=1122/11;round-tlv-b:line=3.33 total=10/2 saved=10 db=1132/11;varwriteback-tlv-b:r=wbb/11 db=1142/12;evaluate-tlv-b:r=7/evb/12/3 ok=No db=1152/13;recref-tlv-b:open=v1 set=rrb db=1162/11;transfer-tlv-b:r=1/u1/20 db=1172/21;clearinit-tlv-b:clear=0//[] init=1//0 db=1182/1;assign-tlv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1113/11;assigntemp-tlv-a:r=taa rt=No ta=1 db=1123/11;round-tlv-a:line=3.33 total=10/2 saved=10 db=1133/11;varwriteback-tlv-a:r=wba/11 db=1143/12;evaluate-tlv-a:r=7/eva/12/3 ok=No db=1153/13;recref-tlv-a:open=v1 set=rra db=1163/11;transfer-tlv-a:r=1/u1/20 db=1173/21;clearinit-tlv-a:clear=0//[] init=1//0 db=1183/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalU_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tlu-p,w-assigntemp-tlu-p,w-round-tlu-p,w-varwriteback-tlu-p,w-evaluate-tlu-p,w-recref-tlu-p,w-transfer-tlu-p,w-clearinit-tlu-p,mf,w-assign-tlu-b,w-assigntemp-tlu-b,w-round-tlu-b,w-varwriteback-tlu-b,w-evaluate-tlu-b,w-recref-tlu-b,w-transfer-tlu-b,w-clearinit-tlu-b,mf,w-assign-tlu-a,w-assigntemp-tlu-a,w-round-tlu-a,w-varwriteback-tlu-a,w-evaluate-tlu-a,w-recref-tlu-a,w-transfer-tlu-a,w-clearinit-tlu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlu-p:r=tap rt=No ta=1;round-tlu-p:line=6.67 total=20/2 saved=20;varwriteback-tlu-p:r=wbp/21;evaluate-tlu-p:r=7/evp/12/3 ok=No;recref-tlu-p:open=u1 set=rrp;transfer-tlu-p:r=1/v1/10;clearinit-tlu-p:clear=0//[] init=1//0;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlu-b:r=tab rt=No ta=1;round-tlu-b:line=6.67 total=20/2 saved=20;varwriteback-tlu-b:r=wbb/21;evaluate-tlu-b:r=7/evb/12/3 ok=No;recref-tlu-b:open=u1 set=rrb;transfer-tlu-b:r=1/v1/10;clearinit-tlu-b:clear=0//[] init=1//0;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlu-a:r=taa rt=No ta=1;round-tlu-a:line=6.67 total=20/2 saved=20;varwriteback-tlu-a:r=wba/21;evaluate-tlu-a:r=7/eva/12/3 ok=No;recref-tlu-a:open=u1 set=rra;transfer-tlu-a:r=1/v1/10;clearinit-tlu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalU_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tlu-p,w-assigntemp-tlu-p,w-round-tlu-p,w-varwriteback-tlu-p,w-evaluate-tlu-p,w-recref-tlu-p,w-transfer-tlu-p,w-clearinit-tlu-p,mf,w-assign-tlu-b,w-assigntemp-tlu-b,w-round-tlu-b,w-varwriteback-tlu-b,w-evaluate-tlu-b,w-recref-tlu-b,w-transfer-tlu-b,w-clearinit-tlu-b,ml,w-assign-tlu-a,w-assigntemp-tlu-a,w-round-tlu-a,w-varwriteback-tlu-a,w-evaluate-tlu-a,w-recref-tlu-a,w-transfer-tlu-a,w-clearinit-tlu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlu-p:r=tap rt=No ta=1;round-tlu-p:line=6.67 total=20/2 saved=20;varwriteback-tlu-p:r=wbp/21;evaluate-tlu-p:r=7/evp/12/3 ok=No;recref-tlu-p:open=u1 set=rrp;transfer-tlu-p:r=1/v1/10;clearinit-tlu-p:clear=0//[] init=1//0;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlu-b:r=tab rt=No ta=1;round-tlu-b:line=6.67 total=20/2 saved=20;varwriteback-tlu-b:r=wbb/21;evaluate-tlu-b:r=7/evb/12/3 ok=No;recref-tlu-b:open=u1 set=rrb;transfer-tlu-b:r=1/v1/10;clearinit-tlu-b:clear=0//[] init=1//0;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlu-a:r=taa rt=No ta=1;round-tlu-a:line=6.67 total=20/2 saved=20;varwriteback-tlu-a:r=wba/21;evaluate-tlu-a:r=7/eva/12/3 ok=No;recref-tlu-a:open=u1 set=rra;transfer-tlu-a:r=1/v1/10;clearinit-tlu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalU_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tlu-p,w-assigntemp-tlu-p,w-round-tlu-p,w-varwriteback-tlu-p,w-evaluate-tlu-p,w-recref-tlu-p,w-transfer-tlu-p,w-clearinit-tlu-p,mf,w-assign-tlu-b,w-assigntemp-tlu-b,w-round-tlu-b,w-varwriteback-tlu-b,w-evaluate-tlu-b,w-recref-tlu-b,w-transfer-tlu-b,w-clearinit-tlu-b,mf,w-assign-tlu-a,w-assigntemp-tlu-a,w-round-tlu-a,w-varwriteback-tlu-a,w-evaluate-tlu-a,w-recref-tlu-a,w-transfer-tlu-a,w-clearinit-tlu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlu-p:r=tap rt=No ta=1;round-tlu-p:line=6.67 total=20/2 saved=20;varwriteback-tlu-p:r=wbp/21;evaluate-tlu-p:r=7/evp/12/3 ok=No;recref-tlu-p:open=u1 set=rrp;transfer-tlu-p:r=1/v1/10;clearinit-tlu-p:clear=0//[] init=1//0;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlu-b:r=tab rt=No ta=1;round-tlu-b:line=6.67 total=20/2 saved=20;varwriteback-tlu-b:r=wbb/21;evaluate-tlu-b:r=7/evb/12/3 ok=No;recref-tlu-b:open=u1 set=rrb;transfer-tlu-b:r=1/v1/10;clearinit-tlu-b:clear=0//[] init=1//0;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlu-a:r=taa rt=No ta=1;round-tlu-a:line=6.67 total=20/2 saved=20;varwriteback-tlu-a:r=wba/21;evaluate-tlu-a:r=7/eva/12/3 ok=No;recref-tlu-a:open=u1 set=rra;transfer-tlu-a:r=1/v1/10;clearinit-tlu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalU_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tlu-p,w-assigntemp-tlu-p,w-round-tlu-p,w-varwriteback-tlu-p,w-evaluate-tlu-p,w-recref-tlu-p,w-transfer-tlu-p,w-clearinit-tlu-p,mf,w-assign-tlu-b,w-assigntemp-tlu-b,w-round-tlu-b,w-varwriteback-tlu-b,w-evaluate-tlu-b,w-recref-tlu-b,w-transfer-tlu-b,w-clearinit-tlu-b,ml,w-assign-tlu-a,w-assigntemp-tlu-a,w-round-tlu-a,w-varwriteback-tlu-a,w-evaluate-tlu-a,w-recref-tlu-a,w-transfer-tlu-a,w-clearinit-tlu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tlu-p:r=tap rt=No ta=1;round-tlu-p:line=6.67 total=20/2 saved=20;varwriteback-tlu-p:r=wbp/21;evaluate-tlu-p:r=7/evp/12/3 ok=No;recref-tlu-p:open=u1 set=rrp;transfer-tlu-p:r=1/v1/10;clearinit-tlu-p:clear=0//[] init=1//0;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tlu-b:r=tab rt=No ta=1;round-tlu-b:line=6.67 total=20/2 saved=20;varwriteback-tlu-b:r=wbb/21;evaluate-tlu-b:r=7/evb/12/3 ok=No;recref-tlu-b:open=u1 set=rrb;transfer-tlu-b:r=1/v1/10;clearinit-tlu-b:clear=0//[] init=1//0;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tlu-a:r=taa rt=No ta=1;round-tlu-a:line=6.67 total=20/2 saved=20;varwriteback-tlu-a:r=wba/21;evaluate-tlu-a:r=7/eva/12/3 ok=No;recref-tlu-a:open=u1 set=rra;transfer-tlu-a:r=1/v1/10;clearinit-tlu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalU_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tlu-p,x-assigntemp-tlu-p,x-round-tlu-p,x-varwriteback-tlu-p,x-evaluate-tlu-p,x-recref-tlu-p,x-transfer-tlu-p,x-clearinit-tlu-p,mf,x-assign-tlu-b,x-assigntemp-tlu-b,x-round-tlu-b,x-varwriteback-tlu-b,x-evaluate-tlu-b,x-recref-tlu-b,x-transfer-tlu-b,x-clearinit-tlu-b,mf,x-assign-tlu-a,x-assigntemp-tlu-a,x-round-tlu-a,x-varwriteback-tlu-a,x-evaluate-tlu-a,x-recref-tlu-a,x-transfer-tlu-a,x-clearinit-tlu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1211/21;assigntemp-tlu-p:r=tap rt=No ta=1 db=1221/21;round-tlu-p:line=6.67 total=20/2 saved=20 db=1231/21;varwriteback-tlu-p:r=wbp/21 db=1241/22;evaluate-tlu-p:r=7/evp/12/3 ok=No db=1251/13;recref-tlu-p:open=u1 set=rrp db=1261/21;transfer-tlu-p:r=1/v1/10 db=1271/11;clearinit-tlu-p:clear=0//[] init=1//0 db=1281/1;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1212/21;assigntemp-tlu-b:r=tab rt=No ta=1 db=1222/21;round-tlu-b:line=6.67 total=20/2 saved=20 db=1232/21;varwriteback-tlu-b:r=wbb/21 db=1242/22;evaluate-tlu-b:r=7/evb/12/3 ok=No db=1252/13;recref-tlu-b:open=u1 set=rrb db=1262/21;transfer-tlu-b:r=1/v1/10 db=1272/11;clearinit-tlu-b:clear=0//[] init=1//0 db=1282/1;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1213/21;assigntemp-tlu-a:r=taa rt=No ta=1 db=1223/21;round-tlu-a:line=6.67 total=20/2 saved=20 db=1233/21;varwriteback-tlu-a:r=wba/21 db=1243/22;evaluate-tlu-a:r=7/eva/12/3 ok=No db=1253/13;recref-tlu-a:open=u1 set=rra db=1263/21;transfer-tlu-a:r=1/v1/10 db=1273/11;clearinit-tlu-a:clear=0//[] init=1//0 db=1283/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalU_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tlu-p,x-assigntemp-tlu-p,x-round-tlu-p,x-varwriteback-tlu-p,x-evaluate-tlu-p,x-recref-tlu-p,x-transfer-tlu-p,x-clearinit-tlu-p,mf,x-assign-tlu-b,x-assigntemp-tlu-b,x-round-tlu-b,x-varwriteback-tlu-b,x-evaluate-tlu-b,x-recref-tlu-b,x-transfer-tlu-b,x-clearinit-tlu-b,ml,x-assign-tlu-a,x-assigntemp-tlu-a,x-round-tlu-a,x-varwriteback-tlu-a,x-evaluate-tlu-a,x-recref-tlu-a,x-transfer-tlu-a,x-clearinit-tlu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1211/21;assigntemp-tlu-p:r=tap rt=No ta=1 db=1221/21;round-tlu-p:line=6.67 total=20/2 saved=20 db=1231/21;varwriteback-tlu-p:r=wbp/21 db=1241/22;evaluate-tlu-p:r=7/evp/12/3 ok=No db=1251/13;recref-tlu-p:open=u1 set=rrp db=1261/21;transfer-tlu-p:r=1/v1/10 db=1271/11;clearinit-tlu-p:clear=0//[] init=1//0 db=1281/1;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1212/21;assigntemp-tlu-b:r=tab rt=No ta=1 db=1222/21;round-tlu-b:line=6.67 total=20/2 saved=20 db=1232/21;varwriteback-tlu-b:r=wbb/21 db=1242/22;evaluate-tlu-b:r=7/evb/12/3 ok=No db=1252/13;recref-tlu-b:open=u1 set=rrb db=1262/21;transfer-tlu-b:r=1/v1/10 db=1272/11;clearinit-tlu-b:clear=0//[] init=1//0 db=1282/1;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1213/21;assigntemp-tlu-a:r=taa rt=No ta=1 db=1223/21;round-tlu-a:line=6.67 total=20/2 saved=20 db=1233/21;varwriteback-tlu-a:r=wba/21 db=1243/22;evaluate-tlu-a:r=7/eva/12/3 ok=No db=1253/13;recref-tlu-a:open=u1 set=rra db=1263/21;transfer-tlu-a:r=1/v1/10 db=1273/11;clearinit-tlu-a:clear=0//[] init=1//0 db=1283/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalU_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tlu-p,x-assigntemp-tlu-p,x-round-tlu-p,x-varwriteback-tlu-p,x-evaluate-tlu-p,x-recref-tlu-p,x-transfer-tlu-p,x-clearinit-tlu-p,mf,x-assign-tlu-b,x-assigntemp-tlu-b,x-round-tlu-b,x-varwriteback-tlu-b,x-evaluate-tlu-b,x-recref-tlu-b,x-transfer-tlu-b,x-clearinit-tlu-b,mf,x-assign-tlu-a,x-assigntemp-tlu-a,x-round-tlu-a,x-varwriteback-tlu-a,x-evaluate-tlu-a,x-recref-tlu-a,x-transfer-tlu-a,x-clearinit-tlu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1211/21;assigntemp-tlu-p:r=tap rt=No ta=1 db=1221/21;round-tlu-p:line=6.67 total=20/2 saved=20 db=1231/21;varwriteback-tlu-p:r=wbp/21 db=1241/22;evaluate-tlu-p:r=7/evp/12/3 ok=No db=1251/13;recref-tlu-p:open=u1 set=rrp db=1261/21;transfer-tlu-p:r=1/v1/10 db=1271/11;clearinit-tlu-p:clear=0//[] init=1//0 db=1281/1;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1212/21;assigntemp-tlu-b:r=tab rt=No ta=1 db=1222/21;round-tlu-b:line=6.67 total=20/2 saved=20 db=1232/21;varwriteback-tlu-b:r=wbb/21 db=1242/22;evaluate-tlu-b:r=7/evb/12/3 ok=No db=1252/13;recref-tlu-b:open=u1 set=rrb db=1262/21;transfer-tlu-b:r=1/v1/10 db=1272/11;clearinit-tlu-b:clear=0//[] init=1//0 db=1282/1;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1213/21;assigntemp-tlu-a:r=taa rt=No ta=1 db=1223/21;round-tlu-a:line=6.67 total=20/2 saved=20 db=1233/21;varwriteback-tlu-a:r=wba/21 db=1243/22;evaluate-tlu-a:r=7/eva/12/3 ok=No db=1253/13;recref-tlu-a:open=u1 set=rra db=1263/21;transfer-tlu-a:r=1/v1/10 db=1273/11;clearinit-tlu-a:clear=0//[] init=1//0 db=1283/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecLocalU_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tlu-p,x-assigntemp-tlu-p,x-round-tlu-p,x-varwriteback-tlu-p,x-evaluate-tlu-p,x-recref-tlu-p,x-transfer-tlu-p,x-clearinit-tlu-p,mf,x-assign-tlu-b,x-assigntemp-tlu-b,x-round-tlu-b,x-varwriteback-tlu-b,x-evaluate-tlu-b,x-recref-tlu-b,x-transfer-tlu-b,x-clearinit-tlu-b,ml,x-assign-tlu-a,x-assigntemp-tlu-a,x-round-tlu-a,x-varwriteback-tlu-a,x-evaluate-tlu-a,x-recref-tlu-a,x-transfer-tlu-a,x-clearinit-tlu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=25;');
        Observer.Expect('write log', 'assign-tlu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1211/21;assigntemp-tlu-p:r=tap rt=No ta=1 db=1221/21;round-tlu-p:line=6.67 total=20/2 saved=20 db=1231/21;varwriteback-tlu-p:r=wbp/21 db=1241/22;evaluate-tlu-p:r=7/evp/12/3 ok=No db=1251/13;recref-tlu-p:open=u1 set=rrp db=1261/21;transfer-tlu-p:r=1/v1/10 db=1271/11;clearinit-tlu-p:clear=0//[] init=1//0 db=1281/1;assign-tlu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1212/21;assigntemp-tlu-b:r=tab rt=No ta=1 db=1222/21;round-tlu-b:line=6.67 total=20/2 saved=20 db=1232/21;varwriteback-tlu-b:r=wbb/21 db=1242/22;evaluate-tlu-b:r=7/evb/12/3 ok=No db=1252/13;recref-tlu-b:open=u1 set=rrb db=1262/21;transfer-tlu-b:r=1/v1/10 db=1272/11;clearinit-tlu-b:clear=0//[] init=1//0 db=1282/1;assign-tlu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1213/21;assigntemp-tlu-a:r=taa rt=No ta=1 db=1223/21;round-tlu-a:line=6.67 total=20/2 saved=20 db=1233/21;varwriteback-tlu-a:r=wba/21 db=1243/22;evaluate-tlu-a:r=7/eva/12/3 ok=No db=1253/13;recref-tlu-a:open=u1 set=rra db=1263/21;transfer-tlu-a:r=1/v1/10 db=1273/11;clearinit-tlu-a:clear=0//[] init=1//0 db=1283/1;');
        Observer.Expect('caller rows', 'after v=1 u=25');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=25 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalV_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tgv-p,w-assigntemp-tgv-p,w-round-tgv-p,w-varwriteback-tgv-p,w-evaluate-tgv-p,w-recref-tgv-p,w-transfer-tgv-p,w-clearinit-tgv-p,mf,w-assign-tgv-b,w-assigntemp-tgv-b,w-round-tgv-b,w-varwriteback-tgv-b,w-evaluate-tgv-b,w-recref-tgv-b,w-transfer-tgv-b,w-clearinit-tgv-b,mf,w-assign-tgv-a,w-assigntemp-tgv-a,w-round-tgv-a,w-varwriteback-tgv-a,w-evaluate-tgv-a,w-recref-tgv-a,w-transfer-tgv-a,w-clearinit-tgv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgv-p:r=tap rt=No ta=1;round-tgv-p:line=3.33 total=20/2 saved=10;varwriteback-tgv-p:r=wbp/11;evaluate-tgv-p:r=7/evp/12/3 ok=No;recref-tgv-p:open=v1 set=rrp;transfer-tgv-p:r=1/u1/20;clearinit-tgv-p:clear=0//[] init=1//0;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgv-b:r=tab rt=No ta=1;round-tgv-b:line=3.33 total=20/2 saved=10;varwriteback-tgv-b:r=wbb/11;evaluate-tgv-b:r=7/evb/12/3 ok=No;recref-tgv-b:open=v1 set=rrb;transfer-tgv-b:r=1/u1/20;clearinit-tgv-b:clear=0//[] init=1//0;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgv-a:r=taa rt=No ta=1;round-tgv-a:line=3.33 total=20/2 saved=10;varwriteback-tgv-a:r=wba/11;evaluate-tgv-a:r=7/eva/12/3 ok=No;recref-tgv-a:open=v1 set=rra;transfer-tgv-a:r=1/u1/20;clearinit-tgv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalV_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tgv-p,w-assigntemp-tgv-p,w-round-tgv-p,w-varwriteback-tgv-p,w-evaluate-tgv-p,w-recref-tgv-p,w-transfer-tgv-p,w-clearinit-tgv-p,mf,w-assign-tgv-b,w-assigntemp-tgv-b,w-round-tgv-b,w-varwriteback-tgv-b,w-evaluate-tgv-b,w-recref-tgv-b,w-transfer-tgv-b,w-clearinit-tgv-b,ml,w-assign-tgv-a,w-assigntemp-tgv-a,w-round-tgv-a,w-varwriteback-tgv-a,w-evaluate-tgv-a,w-recref-tgv-a,w-transfer-tgv-a,w-clearinit-tgv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgv-p:r=tap rt=No ta=1;round-tgv-p:line=3.33 total=20/2 saved=10;varwriteback-tgv-p:r=wbp/11;evaluate-tgv-p:r=7/evp/12/3 ok=No;recref-tgv-p:open=v1 set=rrp;transfer-tgv-p:r=1/u1/20;clearinit-tgv-p:clear=0//[] init=1//0;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgv-b:r=tab rt=No ta=1;round-tgv-b:line=3.33 total=20/2 saved=10;varwriteback-tgv-b:r=wbb/11;evaluate-tgv-b:r=7/evb/12/3 ok=No;recref-tgv-b:open=v1 set=rrb;transfer-tgv-b:r=1/u1/20;clearinit-tgv-b:clear=0//[] init=1//0;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgv-a:r=taa rt=No ta=1;round-tgv-a:line=3.33 total=20/2 saved=10;varwriteback-tgv-a:r=wba/11;evaluate-tgv-a:r=7/eva/12/3 ok=No;recref-tgv-a:open=v1 set=rra;transfer-tgv-a:r=1/u1/20;clearinit-tgv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalV_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tgv-p,w-assigntemp-tgv-p,w-round-tgv-p,w-varwriteback-tgv-p,w-evaluate-tgv-p,w-recref-tgv-p,w-transfer-tgv-p,w-clearinit-tgv-p,mf,w-assign-tgv-b,w-assigntemp-tgv-b,w-round-tgv-b,w-varwriteback-tgv-b,w-evaluate-tgv-b,w-recref-tgv-b,w-transfer-tgv-b,w-clearinit-tgv-b,mf,w-assign-tgv-a,w-assigntemp-tgv-a,w-round-tgv-a,w-varwriteback-tgv-a,w-evaluate-tgv-a,w-recref-tgv-a,w-transfer-tgv-a,w-clearinit-tgv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgv-p:r=tap rt=No ta=1;round-tgv-p:line=3.33 total=20/2 saved=10;varwriteback-tgv-p:r=wbp/11;evaluate-tgv-p:r=7/evp/12/3 ok=No;recref-tgv-p:open=v1 set=rrp;transfer-tgv-p:r=1/u1/20;clearinit-tgv-p:clear=0//[] init=1//0;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgv-b:r=tab rt=No ta=1;round-tgv-b:line=3.33 total=20/2 saved=10;varwriteback-tgv-b:r=wbb/11;evaluate-tgv-b:r=7/evb/12/3 ok=No;recref-tgv-b:open=v1 set=rrb;transfer-tgv-b:r=1/u1/20;clearinit-tgv-b:clear=0//[] init=1//0;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgv-a:r=taa rt=No ta=1;round-tgv-a:line=3.33 total=20/2 saved=10;varwriteback-tgv-a:r=wba/11;evaluate-tgv-a:r=7/eva/12/3 ok=No;recref-tgv-a:open=v1 set=rra;transfer-tgv-a:r=1/u1/20;clearinit-tgv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalV_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tgv-p,w-assigntemp-tgv-p,w-round-tgv-p,w-varwriteback-tgv-p,w-evaluate-tgv-p,w-recref-tgv-p,w-transfer-tgv-p,w-clearinit-tgv-p,mf,w-assign-tgv-b,w-assigntemp-tgv-b,w-round-tgv-b,w-varwriteback-tgv-b,w-evaluate-tgv-b,w-recref-tgv-b,w-transfer-tgv-b,w-clearinit-tgv-b,ml,w-assign-tgv-a,w-assigntemp-tgv-a,w-round-tgv-a,w-varwriteback-tgv-a,w-evaluate-tgv-a,w-recref-tgv-a,w-transfer-tgv-a,w-clearinit-tgv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgv-p:r=tap rt=No ta=1;round-tgv-p:line=3.33 total=20/2 saved=10;varwriteback-tgv-p:r=wbp/11;evaluate-tgv-p:r=7/evp/12/3 ok=No;recref-tgv-p:open=v1 set=rrp;transfer-tgv-p:r=1/u1/20;clearinit-tgv-p:clear=0//[] init=1//0;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgv-b:r=tab rt=No ta=1;round-tgv-b:line=3.33 total=20/2 saved=10;varwriteback-tgv-b:r=wbb/11;evaluate-tgv-b:r=7/evb/12/3 ok=No;recref-tgv-b:open=v1 set=rrb;transfer-tgv-b:r=1/u1/20;clearinit-tgv-b:clear=0//[] init=1//0;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgv-a:r=taa rt=No ta=1;round-tgv-a:line=3.33 total=20/2 saved=10;varwriteback-tgv-a:r=wba/11;evaluate-tgv-a:r=7/eva/12/3 ok=No;recref-tgv-a:open=v1 set=rra;transfer-tgv-a:r=1/u1/20;clearinit-tgv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalV_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tgv-p,x-assigntemp-tgv-p,x-round-tgv-p,x-varwriteback-tgv-p,x-evaluate-tgv-p,x-recref-tgv-p,x-transfer-tgv-p,x-clearinit-tgv-p,mf,x-assign-tgv-b,x-assigntemp-tgv-b,x-round-tgv-b,x-varwriteback-tgv-b,x-evaluate-tgv-b,x-recref-tgv-b,x-transfer-tgv-b,x-clearinit-tgv-b,mf,x-assign-tgv-a,x-assigntemp-tgv-a,x-round-tgv-a,x-varwriteback-tgv-a,x-evaluate-tgv-a,x-recref-tgv-a,x-transfer-tgv-a,x-clearinit-tgv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1311/11;assigntemp-tgv-p:r=tap rt=No ta=1 db=1321/11;round-tgv-p:line=3.33 total=21/2 saved=10 db=1331/22;varwriteback-tgv-p:r=wbp/11 db=1341/12;evaluate-tgv-p:r=7/evp/12/3 ok=No db=1351/13;recref-tgv-p:open=v1 set=rrp db=1361/11;transfer-tgv-p:r=1/u1/20 db=1371/21;clearinit-tgv-p:clear=0//[] init=1//0 db=1381/1;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1312/11;assigntemp-tgv-b:r=tab rt=No ta=1 db=1322/11;round-tgv-b:line=3.33 total=21/2 saved=10 db=1332/22;varwriteback-tgv-b:r=wbb/11 db=1342/12;evaluate-tgv-b:r=7/evb/12/3 ok=No db=1352/13;recref-tgv-b:open=v1 set=rrb db=1362/11;transfer-tgv-b:r=1/u1/20 db=1372/21;clearinit-tgv-b:clear=0//[] init=1//0 db=1382/1;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1313/11;assigntemp-tgv-a:r=taa rt=No ta=1 db=1323/11;round-tgv-a:line=3.33 total=21/2 saved=10 db=1333/22;varwriteback-tgv-a:r=wba/11 db=1343/12;evaluate-tgv-a:r=7/eva/12/3 ok=No db=1353/13;recref-tgv-a:open=v1 set=rra db=1363/11;transfer-tgv-a:r=1/u1/20 db=1373/21;clearinit-tgv-a:clear=0//[] init=1//0 db=1383/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalV_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tgv-p,x-assigntemp-tgv-p,x-round-tgv-p,x-varwriteback-tgv-p,x-evaluate-tgv-p,x-recref-tgv-p,x-transfer-tgv-p,x-clearinit-tgv-p,mf,x-assign-tgv-b,x-assigntemp-tgv-b,x-round-tgv-b,x-varwriteback-tgv-b,x-evaluate-tgv-b,x-recref-tgv-b,x-transfer-tgv-b,x-clearinit-tgv-b,ml,x-assign-tgv-a,x-assigntemp-tgv-a,x-round-tgv-a,x-varwriteback-tgv-a,x-evaluate-tgv-a,x-recref-tgv-a,x-transfer-tgv-a,x-clearinit-tgv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1311/11;assigntemp-tgv-p:r=tap rt=No ta=1 db=1321/11;round-tgv-p:line=3.33 total=21/2 saved=10 db=1331/22;varwriteback-tgv-p:r=wbp/11 db=1341/12;evaluate-tgv-p:r=7/evp/12/3 ok=No db=1351/13;recref-tgv-p:open=v1 set=rrp db=1361/11;transfer-tgv-p:r=1/u1/20 db=1371/21;clearinit-tgv-p:clear=0//[] init=1//0 db=1381/1;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1312/11;assigntemp-tgv-b:r=tab rt=No ta=1 db=1322/11;round-tgv-b:line=3.33 total=21/2 saved=10 db=1332/22;varwriteback-tgv-b:r=wbb/11 db=1342/12;evaluate-tgv-b:r=7/evb/12/3 ok=No db=1352/13;recref-tgv-b:open=v1 set=rrb db=1362/11;transfer-tgv-b:r=1/u1/20 db=1372/21;clearinit-tgv-b:clear=0//[] init=1//0 db=1382/1;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1313/11;assigntemp-tgv-a:r=taa rt=No ta=1 db=1323/11;round-tgv-a:line=3.33 total=21/2 saved=10 db=1333/22;varwriteback-tgv-a:r=wba/11 db=1343/12;evaluate-tgv-a:r=7/eva/12/3 ok=No db=1353/13;recref-tgv-a:open=v1 set=rra db=1363/11;transfer-tgv-a:r=1/u1/20 db=1373/21;clearinit-tgv-a:clear=0//[] init=1//0 db=1383/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalV_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tgv-p,x-assigntemp-tgv-p,x-round-tgv-p,x-varwriteback-tgv-p,x-evaluate-tgv-p,x-recref-tgv-p,x-transfer-tgv-p,x-clearinit-tgv-p,mf,x-assign-tgv-b,x-assigntemp-tgv-b,x-round-tgv-b,x-varwriteback-tgv-b,x-evaluate-tgv-b,x-recref-tgv-b,x-transfer-tgv-b,x-clearinit-tgv-b,mf,x-assign-tgv-a,x-assigntemp-tgv-a,x-round-tgv-a,x-varwriteback-tgv-a,x-evaluate-tgv-a,x-recref-tgv-a,x-transfer-tgv-a,x-clearinit-tgv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1311/11;assigntemp-tgv-p:r=tap rt=No ta=1 db=1321/11;round-tgv-p:line=3.33 total=21/2 saved=10 db=1331/22;varwriteback-tgv-p:r=wbp/11 db=1341/12;evaluate-tgv-p:r=7/evp/12/3 ok=No db=1351/13;recref-tgv-p:open=v1 set=rrp db=1361/11;transfer-tgv-p:r=1/u1/20 db=1371/21;clearinit-tgv-p:clear=0//[] init=1//0 db=1381/1;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1312/11;assigntemp-tgv-b:r=tab rt=No ta=1 db=1322/11;round-tgv-b:line=3.33 total=21/2 saved=10 db=1332/22;varwriteback-tgv-b:r=wbb/11 db=1342/12;evaluate-tgv-b:r=7/evb/12/3 ok=No db=1352/13;recref-tgv-b:open=v1 set=rrb db=1362/11;transfer-tgv-b:r=1/u1/20 db=1372/21;clearinit-tgv-b:clear=0//[] init=1//0 db=1382/1;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1313/11;assigntemp-tgv-a:r=taa rt=No ta=1 db=1323/11;round-tgv-a:line=3.33 total=21/2 saved=10 db=1333/22;varwriteback-tgv-a:r=wba/11 db=1343/12;evaluate-tgv-a:r=7/eva/12/3 ok=No db=1353/13;recref-tgv-a:open=v1 set=rra db=1363/11;transfer-tgv-a:r=1/u1/20 db=1373/21;clearinit-tgv-a:clear=0//[] init=1//0 db=1383/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalV_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tgv-p,x-assigntemp-tgv-p,x-round-tgv-p,x-varwriteback-tgv-p,x-evaluate-tgv-p,x-recref-tgv-p,x-transfer-tgv-p,x-clearinit-tgv-p,mf,x-assign-tgv-b,x-assigntemp-tgv-b,x-round-tgv-b,x-varwriteback-tgv-b,x-evaluate-tgv-b,x-recref-tgv-b,x-transfer-tgv-b,x-clearinit-tgv-b,ml,x-assign-tgv-a,x-assigntemp-tgv-a,x-round-tgv-a,x-varwriteback-tgv-a,x-evaluate-tgv-a,x-recref-tgv-a,x-transfer-tgv-a,x-clearinit-tgv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=25 u=1;');
        Observer.Expect('write log', 'assign-tgv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1311/11;assigntemp-tgv-p:r=tap rt=No ta=1 db=1321/11;round-tgv-p:line=3.33 total=21/2 saved=10 db=1331/22;varwriteback-tgv-p:r=wbp/11 db=1341/12;evaluate-tgv-p:r=7/evp/12/3 ok=No db=1351/13;recref-tgv-p:open=v1 set=rrp db=1361/11;transfer-tgv-p:r=1/u1/20 db=1371/21;clearinit-tgv-p:clear=0//[] init=1//0 db=1381/1;assign-tgv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1312/11;assigntemp-tgv-b:r=tab rt=No ta=1 db=1322/11;round-tgv-b:line=3.33 total=21/2 saved=10 db=1332/22;varwriteback-tgv-b:r=wbb/11 db=1342/12;evaluate-tgv-b:r=7/evb/12/3 ok=No db=1352/13;recref-tgv-b:open=v1 set=rrb db=1362/11;transfer-tgv-b:r=1/u1/20 db=1372/21;clearinit-tgv-b:clear=0//[] init=1//0 db=1382/1;assign-tgv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1313/11;assigntemp-tgv-a:r=taa rt=No ta=1 db=1323/11;round-tgv-a:line=3.33 total=21/2 saved=10 db=1333/22;varwriteback-tgv-a:r=wba/11 db=1343/12;evaluate-tgv-a:r=7/eva/12/3 ok=No db=1353/13;recref-tgv-a:open=v1 set=rra db=1363/11;transfer-tgv-a:r=1/u1/20 db=1373/21;clearinit-tgv-a:clear=0//[] init=1//0 db=1383/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalU_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tgu-p,w-assigntemp-tgu-p,w-round-tgu-p,w-varwriteback-tgu-p,w-evaluate-tgu-p,w-recref-tgu-p,w-transfer-tgu-p,w-clearinit-tgu-p,mf,w-assign-tgu-b,w-assigntemp-tgu-b,w-round-tgu-b,w-varwriteback-tgu-b,w-evaluate-tgu-b,w-recref-tgu-b,w-transfer-tgu-b,w-clearinit-tgu-b,mf,w-assign-tgu-a,w-assigntemp-tgu-a,w-round-tgu-a,w-varwriteback-tgu-a,w-evaluate-tgu-a,w-recref-tgu-a,w-transfer-tgu-a,w-clearinit-tgu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgu-p:r=tap rt=No ta=1;round-tgu-p:line=6.67 total=40/2 saved=20;varwriteback-tgu-p:r=wbp/21;evaluate-tgu-p:r=7/evp/12/3 ok=No;recref-tgu-p:open=u1 set=rrp;transfer-tgu-p:r=1/v1/10;clearinit-tgu-p:clear=0//[] init=1//0;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgu-b:r=tab rt=No ta=1;round-tgu-b:line=6.67 total=40/2 saved=20;varwriteback-tgu-b:r=wbb/21;evaluate-tgu-b:r=7/evb/12/3 ok=No;recref-tgu-b:open=u1 set=rrb;transfer-tgu-b:r=1/v1/10;clearinit-tgu-b:clear=0//[] init=1//0;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgu-a:r=taa rt=No ta=1;round-tgu-a:line=6.67 total=40/2 saved=20;varwriteback-tgu-a:r=wba/21;evaluate-tgu-a:r=7/eva/12/3 ok=No;recref-tgu-a:open=u1 set=rra;transfer-tgu-a:r=1/v1/10;clearinit-tgu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalU_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tgu-p,w-assigntemp-tgu-p,w-round-tgu-p,w-varwriteback-tgu-p,w-evaluate-tgu-p,w-recref-tgu-p,w-transfer-tgu-p,w-clearinit-tgu-p,mf,w-assign-tgu-b,w-assigntemp-tgu-b,w-round-tgu-b,w-varwriteback-tgu-b,w-evaluate-tgu-b,w-recref-tgu-b,w-transfer-tgu-b,w-clearinit-tgu-b,ml,w-assign-tgu-a,w-assigntemp-tgu-a,w-round-tgu-a,w-varwriteback-tgu-a,w-evaluate-tgu-a,w-recref-tgu-a,w-transfer-tgu-a,w-clearinit-tgu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgu-p:r=tap rt=No ta=1;round-tgu-p:line=6.67 total=40/2 saved=20;varwriteback-tgu-p:r=wbp/21;evaluate-tgu-p:r=7/evp/12/3 ok=No;recref-tgu-p:open=u1 set=rrp;transfer-tgu-p:r=1/v1/10;clearinit-tgu-p:clear=0//[] init=1//0;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgu-b:r=tab rt=No ta=1;round-tgu-b:line=6.67 total=40/2 saved=20;varwriteback-tgu-b:r=wbb/21;evaluate-tgu-b:r=7/evb/12/3 ok=No;recref-tgu-b:open=u1 set=rrb;transfer-tgu-b:r=1/v1/10;clearinit-tgu-b:clear=0//[] init=1//0;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgu-a:r=taa rt=No ta=1;round-tgu-a:line=6.67 total=40/2 saved=20;varwriteback-tgu-a:r=wba/21;evaluate-tgu-a:r=7/eva/12/3 ok=No;recref-tgu-a:open=u1 set=rra;transfer-tgu-a:r=1/v1/10;clearinit-tgu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalU_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tgu-p,w-assigntemp-tgu-p,w-round-tgu-p,w-varwriteback-tgu-p,w-evaluate-tgu-p,w-recref-tgu-p,w-transfer-tgu-p,w-clearinit-tgu-p,mf,w-assign-tgu-b,w-assigntemp-tgu-b,w-round-tgu-b,w-varwriteback-tgu-b,w-evaluate-tgu-b,w-recref-tgu-b,w-transfer-tgu-b,w-clearinit-tgu-b,mf,w-assign-tgu-a,w-assigntemp-tgu-a,w-round-tgu-a,w-varwriteback-tgu-a,w-evaluate-tgu-a,w-recref-tgu-a,w-transfer-tgu-a,w-clearinit-tgu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgu-p:r=tap rt=No ta=1;round-tgu-p:line=6.67 total=40/2 saved=20;varwriteback-tgu-p:r=wbp/21;evaluate-tgu-p:r=7/evp/12/3 ok=No;recref-tgu-p:open=u1 set=rrp;transfer-tgu-p:r=1/v1/10;clearinit-tgu-p:clear=0//[] init=1//0;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgu-b:r=tab rt=No ta=1;round-tgu-b:line=6.67 total=40/2 saved=20;varwriteback-tgu-b:r=wbb/21;evaluate-tgu-b:r=7/evb/12/3 ok=No;recref-tgu-b:open=u1 set=rrb;transfer-tgu-b:r=1/v1/10;clearinit-tgu-b:clear=0//[] init=1//0;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgu-a:r=taa rt=No ta=1;round-tgu-a:line=6.67 total=40/2 saved=20;varwriteback-tgu-a:r=wba/21;evaluate-tgu-a:r=7/eva/12/3 ok=No;recref-tgu-a:open=u1 set=rra;transfer-tgu-a:r=1/v1/10;clearinit-tgu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalU_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tgu-p,w-assigntemp-tgu-p,w-round-tgu-p,w-varwriteback-tgu-p,w-evaluate-tgu-p,w-recref-tgu-p,w-transfer-tgu-p,w-clearinit-tgu-p,mf,w-assign-tgu-b,w-assigntemp-tgu-b,w-round-tgu-b,w-varwriteback-tgu-b,w-evaluate-tgu-b,w-recref-tgu-b,w-transfer-tgu-b,w-clearinit-tgu-b,ml,w-assign-tgu-a,w-assigntemp-tgu-a,w-round-tgu-a,w-varwriteback-tgu-a,w-evaluate-tgu-a,w-recref-tgu-a,w-transfer-tgu-a,w-clearinit-tgu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tgu-p:r=tap rt=No ta=1;round-tgu-p:line=6.67 total=40/2 saved=20;varwriteback-tgu-p:r=wbp/21;evaluate-tgu-p:r=7/evp/12/3 ok=No;recref-tgu-p:open=u1 set=rrp;transfer-tgu-p:r=1/v1/10;clearinit-tgu-p:clear=0//[] init=1//0;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tgu-b:r=tab rt=No ta=1;round-tgu-b:line=6.67 total=40/2 saved=20;varwriteback-tgu-b:r=wbb/21;evaluate-tgu-b:r=7/evb/12/3 ok=No;recref-tgu-b:open=u1 set=rrb;transfer-tgu-b:r=1/v1/10;clearinit-tgu-b:clear=0//[] init=1//0;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tgu-a:r=taa rt=No ta=1;round-tgu-a:line=6.67 total=40/2 saved=20;varwriteback-tgu-a:r=wba/21;evaluate-tgu-a:r=7/eva/12/3 ok=No;recref-tgu-a:open=u1 set=rra;transfer-tgu-a:r=1/v1/10;clearinit-tgu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalU_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tgu-p,x-assigntemp-tgu-p,x-round-tgu-p,x-varwriteback-tgu-p,x-evaluate-tgu-p,x-recref-tgu-p,x-transfer-tgu-p,x-clearinit-tgu-p,mf,x-assign-tgu-b,x-assigntemp-tgu-b,x-round-tgu-b,x-varwriteback-tgu-b,x-evaluate-tgu-b,x-recref-tgu-b,x-transfer-tgu-b,x-clearinit-tgu-b,mf,x-assign-tgu-a,x-assigntemp-tgu-a,x-round-tgu-a,x-varwriteback-tgu-a,x-evaluate-tgu-a,x-recref-tgu-a,x-transfer-tgu-a,x-clearinit-tgu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1411/21;assigntemp-tgu-p:r=tap rt=No ta=1 db=1421/21;round-tgu-p:line=6.67 total=41/2 saved=20 db=1431/42;varwriteback-tgu-p:r=wbp/21 db=1441/22;evaluate-tgu-p:r=7/evp/12/3 ok=No db=1451/13;recref-tgu-p:open=u1 set=rrp db=1461/21;transfer-tgu-p:r=1/v1/10 db=1471/11;clearinit-tgu-p:clear=0//[] init=1//0 db=1481/1;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1412/21;assigntemp-tgu-b:r=tab rt=No ta=1 db=1422/21;round-tgu-b:line=6.67 total=41/2 saved=20 db=1432/42;varwriteback-tgu-b:r=wbb/21 db=1442/22;evaluate-tgu-b:r=7/evb/12/3 ok=No db=1452/13;recref-tgu-b:open=u1 set=rrb db=1462/21;transfer-tgu-b:r=1/v1/10 db=1472/11;clearinit-tgu-b:clear=0//[] init=1//0 db=1482/1;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1413/21;assigntemp-tgu-a:r=taa rt=No ta=1 db=1423/21;round-tgu-a:line=6.67 total=41/2 saved=20 db=1433/42;varwriteback-tgu-a:r=wba/21 db=1443/22;evaluate-tgu-a:r=7/eva/12/3 ok=No db=1453/13;recref-tgu-a:open=u1 set=rra db=1463/21;transfer-tgu-a:r=1/v1/10 db=1473/11;clearinit-tgu-a:clear=0//[] init=1//0 db=1483/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalU_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tgu-p,x-assigntemp-tgu-p,x-round-tgu-p,x-varwriteback-tgu-p,x-evaluate-tgu-p,x-recref-tgu-p,x-transfer-tgu-p,x-clearinit-tgu-p,mf,x-assign-tgu-b,x-assigntemp-tgu-b,x-round-tgu-b,x-varwriteback-tgu-b,x-evaluate-tgu-b,x-recref-tgu-b,x-transfer-tgu-b,x-clearinit-tgu-b,ml,x-assign-tgu-a,x-assigntemp-tgu-a,x-round-tgu-a,x-varwriteback-tgu-a,x-evaluate-tgu-a,x-recref-tgu-a,x-transfer-tgu-a,x-clearinit-tgu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1411/21;assigntemp-tgu-p:r=tap rt=No ta=1 db=1421/21;round-tgu-p:line=6.67 total=41/2 saved=20 db=1431/42;varwriteback-tgu-p:r=wbp/21 db=1441/22;evaluate-tgu-p:r=7/evp/12/3 ok=No db=1451/13;recref-tgu-p:open=u1 set=rrp db=1461/21;transfer-tgu-p:r=1/v1/10 db=1471/11;clearinit-tgu-p:clear=0//[] init=1//0 db=1481/1;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1412/21;assigntemp-tgu-b:r=tab rt=No ta=1 db=1422/21;round-tgu-b:line=6.67 total=41/2 saved=20 db=1432/42;varwriteback-tgu-b:r=wbb/21 db=1442/22;evaluate-tgu-b:r=7/evb/12/3 ok=No db=1452/13;recref-tgu-b:open=u1 set=rrb db=1462/21;transfer-tgu-b:r=1/v1/10 db=1472/11;clearinit-tgu-b:clear=0//[] init=1//0 db=1482/1;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1413/21;assigntemp-tgu-a:r=taa rt=No ta=1 db=1423/21;round-tgu-a:line=6.67 total=41/2 saved=20 db=1433/42;varwriteback-tgu-a:r=wba/21 db=1443/22;evaluate-tgu-a:r=7/eva/12/3 ok=No db=1453/13;recref-tgu-a:open=u1 set=rra db=1463/21;transfer-tgu-a:r=1/v1/10 db=1473/11;clearinit-tgu-a:clear=0//[] init=1//0 db=1483/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalU_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tgu-p,x-assigntemp-tgu-p,x-round-tgu-p,x-varwriteback-tgu-p,x-evaluate-tgu-p,x-recref-tgu-p,x-transfer-tgu-p,x-clearinit-tgu-p,mf,x-assign-tgu-b,x-assigntemp-tgu-b,x-round-tgu-b,x-varwriteback-tgu-b,x-evaluate-tgu-b,x-recref-tgu-b,x-transfer-tgu-b,x-clearinit-tgu-b,mf,x-assign-tgu-a,x-assigntemp-tgu-a,x-round-tgu-a,x-varwriteback-tgu-a,x-evaluate-tgu-a,x-recref-tgu-a,x-transfer-tgu-a,x-clearinit-tgu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1411/21;assigntemp-tgu-p:r=tap rt=No ta=1 db=1421/21;round-tgu-p:line=6.67 total=41/2 saved=20 db=1431/42;varwriteback-tgu-p:r=wbp/21 db=1441/22;evaluate-tgu-p:r=7/evp/12/3 ok=No db=1451/13;recref-tgu-p:open=u1 set=rrp db=1461/21;transfer-tgu-p:r=1/v1/10 db=1471/11;clearinit-tgu-p:clear=0//[] init=1//0 db=1481/1;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1412/21;assigntemp-tgu-b:r=tab rt=No ta=1 db=1422/21;round-tgu-b:line=6.67 total=41/2 saved=20 db=1432/42;varwriteback-tgu-b:r=wbb/21 db=1442/22;evaluate-tgu-b:r=7/evb/12/3 ok=No db=1452/13;recref-tgu-b:open=u1 set=rrb db=1462/21;transfer-tgu-b:r=1/v1/10 db=1472/11;clearinit-tgu-b:clear=0//[] init=1//0 db=1482/1;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1413/21;assigntemp-tgu-a:r=taa rt=No ta=1 db=1423/21;round-tgu-a:line=6.67 total=41/2 saved=20 db=1433/42;varwriteback-tgu-a:r=wba/21 db=1443/22;evaluate-tgu-a:r=7/eva/12/3 ok=No db=1453/13;recref-tgu-a:open=u1 set=rra db=1463/21;transfer-tgu-a:r=1/v1/10 db=1473/11;clearinit-tgu-a:clear=0//[] init=1//0 db=1483/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecGlobalU_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tgu-p,x-assigntemp-tgu-p,x-round-tgu-p,x-varwriteback-tgu-p,x-evaluate-tgu-p,x-recref-tgu-p,x-transfer-tgu-p,x-clearinit-tgu-p,mf,x-assign-tgu-b,x-assigntemp-tgu-b,x-round-tgu-b,x-varwriteback-tgu-b,x-evaluate-tgu-b,x-recref-tgu-b,x-transfer-tgu-b,x-clearinit-tgu-b,ml,x-assign-tgu-a,x-assigntemp-tgu-a,x-round-tgu-a,x-varwriteback-tgu-a,x-evaluate-tgu-a,x-recref-tgu-a,x-transfer-tgu-a,x-clearinit-tgu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=25;');
        Observer.Expect('write log', 'assign-tgu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1411/21;assigntemp-tgu-p:r=tap rt=No ta=1 db=1421/21;round-tgu-p:line=6.67 total=41/2 saved=20 db=1431/42;varwriteback-tgu-p:r=wbp/21 db=1441/22;evaluate-tgu-p:r=7/evp/12/3 ok=No db=1451/13;recref-tgu-p:open=u1 set=rrp db=1461/21;transfer-tgu-p:r=1/v1/10 db=1471/11;clearinit-tgu-p:clear=0//[] init=1//0 db=1481/1;assign-tgu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1412/21;assigntemp-tgu-b:r=tab rt=No ta=1 db=1422/21;round-tgu-b:line=6.67 total=41/2 saved=20 db=1432/42;varwriteback-tgu-b:r=wbb/21 db=1442/22;evaluate-tgu-b:r=7/evb/12/3 ok=No db=1452/13;recref-tgu-b:open=u1 set=rrb db=1462/21;transfer-tgu-b:r=1/v1/10 db=1472/11;clearinit-tgu-b:clear=0//[] init=1//0 db=1482/1;assign-tgu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1413/21;assigntemp-tgu-a:r=taa rt=No ta=1 db=1423/21;round-tgu-a:line=6.67 total=41/2 saved=20 db=1433/42;varwriteback-tgu-a:r=wba/21 db=1443/22;evaluate-tgu-a:r=7/eva/12/3 ok=No db=1453/13;recref-tgu-a:open=u1 set=rra db=1463/21;transfer-tgu-a:r=1/v1/10 db=1473/11;clearinit-tgu-a:clear=0//[] init=1//0 db=1483/1;');
        Observer.Expect('caller rows', 'after v=1 u=25');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=25 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecMarker_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tm-p,w-assigntemp-tm-p,w-round-tm-p,w-varwriteback-tm-p,w-evaluate-tm-p,w-recref-tm-p,w-transfer-tm-p,w-clearinit-tm-p,mf,w-assign-tm-b,w-assigntemp-tm-b,w-round-tm-b,w-varwriteback-tm-b,w-evaluate-tm-b,w-recref-tm-b,w-transfer-tm-b,w-clearinit-tm-b,mf,w-assign-tm-a,w-assigntemp-tm-a,w-round-tm-a,w-varwriteback-tm-a,w-evaluate-tm-a,w-recref-tm-a,w-transfer-tm-a,w-clearinit-tm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tm-p:r=tap rt=No ta=1;round-tm-p:line=3.33 total=20/2 saved=10;varwriteback-tm-p:r=wbp/11;evaluate-tm-p:r=7/evp/12/3 ok=No;recref-tm-p:open=v1 set=rrp;transfer-tm-p:r=1/u1/20;clearinit-tm-p:clear=0//[] init=1//0;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tm-b:r=tab rt=No ta=1;round-tm-b:line=3.33 total=20/2 saved=10;varwriteback-tm-b:r=wbb/11;evaluate-tm-b:r=7/evb/12/3 ok=No;recref-tm-b:open=v1 set=rrb;transfer-tm-b:r=1/u1/20;clearinit-tm-b:clear=0//[] init=1//0;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tm-a:r=taa rt=No ta=1;round-tm-a:line=3.33 total=20/2 saved=10;varwriteback-tm-a:r=wba/11;evaluate-tm-a:r=7/eva/12/3 ok=No;recref-tm-a:open=v1 set=rra;transfer-tm-a:r=1/u1/20;clearinit-tm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecMarker_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tm-p,w-assigntemp-tm-p,w-round-tm-p,w-varwriteback-tm-p,w-evaluate-tm-p,w-recref-tm-p,w-transfer-tm-p,w-clearinit-tm-p,mf,w-assign-tm-b,w-assigntemp-tm-b,w-round-tm-b,w-varwriteback-tm-b,w-evaluate-tm-b,w-recref-tm-b,w-transfer-tm-b,w-clearinit-tm-b,ml,w-assign-tm-a,w-assigntemp-tm-a,w-round-tm-a,w-varwriteback-tm-a,w-evaluate-tm-a,w-recref-tm-a,w-transfer-tm-a,w-clearinit-tm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tm-p:r=tap rt=No ta=1;round-tm-p:line=3.33 total=20/2 saved=10;varwriteback-tm-p:r=wbp/11;evaluate-tm-p:r=7/evp/12/3 ok=No;recref-tm-p:open=v1 set=rrp;transfer-tm-p:r=1/u1/20;clearinit-tm-p:clear=0//[] init=1//0;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tm-b:r=tab rt=No ta=1;round-tm-b:line=3.33 total=20/2 saved=10;varwriteback-tm-b:r=wbb/11;evaluate-tm-b:r=7/evb/12/3 ok=No;recref-tm-b:open=v1 set=rrb;transfer-tm-b:r=1/u1/20;clearinit-tm-b:clear=0//[] init=1//0;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tm-a:r=taa rt=No ta=1;round-tm-a:line=3.33 total=20/2 saved=10;varwriteback-tm-a:r=wba/11;evaluate-tm-a:r=7/eva/12/3 ok=No;recref-tm-a:open=v1 set=rra;transfer-tm-a:r=1/u1/20;clearinit-tm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecMarker_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tm-p,w-assigntemp-tm-p,w-round-tm-p,w-varwriteback-tm-p,w-evaluate-tm-p,w-recref-tm-p,w-transfer-tm-p,w-clearinit-tm-p,mf,w-assign-tm-b,w-assigntemp-tm-b,w-round-tm-b,w-varwriteback-tm-b,w-evaluate-tm-b,w-recref-tm-b,w-transfer-tm-b,w-clearinit-tm-b,mf,w-assign-tm-a,w-assigntemp-tm-a,w-round-tm-a,w-varwriteback-tm-a,w-evaluate-tm-a,w-recref-tm-a,w-transfer-tm-a,w-clearinit-tm-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tm-p:r=tap rt=No ta=1;round-tm-p:line=3.33 total=20/2 saved=10;varwriteback-tm-p:r=wbp/11;evaluate-tm-p:r=7/evp/12/3 ok=No;recref-tm-p:open=v1 set=rrp;transfer-tm-p:r=1/u1/20;clearinit-tm-p:clear=0//[] init=1//0;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tm-b:r=tab rt=No ta=1;round-tm-b:line=3.33 total=20/2 saved=10;varwriteback-tm-b:r=wbb/11;evaluate-tm-b:r=7/evb/12/3 ok=No;recref-tm-b:open=v1 set=rrb;transfer-tm-b:r=1/u1/20;clearinit-tm-b:clear=0//[] init=1//0;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tm-a:r=taa rt=No ta=1;round-tm-a:line=3.33 total=20/2 saved=10;varwriteback-tm-a:r=wba/11;evaluate-tm-a:r=7/eva/12/3 ok=No;recref-tm-a:open=v1 set=rra;transfer-tm-a:r=1/u1/20;clearinit-tm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecMarker_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tm-p,w-assigntemp-tm-p,w-round-tm-p,w-varwriteback-tm-p,w-evaluate-tm-p,w-recref-tm-p,w-transfer-tm-p,w-clearinit-tm-p,mf,w-assign-tm-b,w-assigntemp-tm-b,w-round-tm-b,w-varwriteback-tm-b,w-evaluate-tm-b,w-recref-tm-b,w-transfer-tm-b,w-clearinit-tm-b,ml,w-assign-tm-a,w-assigntemp-tm-a,w-round-tm-a,w-varwriteback-tm-a,w-evaluate-tm-a,w-recref-tm-a,w-transfer-tm-a,w-clearinit-tm-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-tm-p:r=tap rt=No ta=1;round-tm-p:line=3.33 total=20/2 saved=10;varwriteback-tm-p:r=wbp/11;evaluate-tm-p:r=7/evp/12/3 ok=No;recref-tm-p:open=v1 set=rrp;transfer-tm-p:r=1/u1/20;clearinit-tm-p:clear=0//[] init=1//0;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-tm-b:r=tab rt=No ta=1;round-tm-b:line=3.33 total=20/2 saved=10;varwriteback-tm-b:r=wbb/11;evaluate-tm-b:r=7/evb/12/3 ok=No;recref-tm-b:open=v1 set=rrb;transfer-tm-b:r=1/u1/20;clearinit-tm-b:clear=0//[] init=1//0;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-tm-a:r=taa rt=No ta=1;round-tm-a:line=3.33 total=20/2 saved=10;varwriteback-tm-a:r=wba/11;evaluate-tm-a:r=7/eva/12/3 ok=No;recref-tm-a:open=v1 set=rra;transfer-tm-a:r=1/u1/20;clearinit-tm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecMarker_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tm-p,x-assigntemp-tm-p,x-round-tm-p,x-varwriteback-tm-p,x-evaluate-tm-p,x-recref-tm-p,x-transfer-tm-p,x-clearinit-tm-p,mf,x-assign-tm-b,x-assigntemp-tm-b,x-round-tm-b,x-varwriteback-tm-b,x-evaluate-tm-b,x-recref-tm-b,x-transfer-tm-b,x-clearinit-tm-b,mf,x-assign-tm-a,x-assigntemp-tm-a,x-round-tm-a,x-varwriteback-tm-a,x-evaluate-tm-a,x-recref-tm-a,x-transfer-tm-a,x-clearinit-tm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1511/11;assigntemp-tm-p:r=tap rt=No ta=1 db=1521/11;round-tm-p:line=3.33 total=21/2 saved=10 db=1531/22;varwriteback-tm-p:r=wbp/11 db=1541/12;evaluate-tm-p:r=7/evp/12/3 ok=No db=1551/13;recref-tm-p:open=v1 set=rrp db=1561/11;transfer-tm-p:r=1/u1/20 db=1571/21;clearinit-tm-p:clear=0//[] init=1//0 db=1581/1;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1512/11;assigntemp-tm-b:r=tab rt=No ta=1 db=1522/11;round-tm-b:line=3.33 total=21/2 saved=10 db=1532/22;varwriteback-tm-b:r=wbb/11 db=1542/12;evaluate-tm-b:r=7/evb/12/3 ok=No db=1552/13;recref-tm-b:open=v1 set=rrb db=1562/11;transfer-tm-b:r=1/u1/20 db=1572/21;clearinit-tm-b:clear=0//[] init=1//0 db=1582/1;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1513/11;assigntemp-tm-a:r=taa rt=No ta=1 db=1523/11;round-tm-a:line=3.33 total=21/2 saved=10 db=1533/22;varwriteback-tm-a:r=wba/11 db=1543/12;evaluate-tm-a:r=7/eva/12/3 ok=No db=1553/13;recref-tm-a:open=v1 set=rra db=1563/11;transfer-tm-a:r=1/u1/20 db=1573/21;clearinit-tm-a:clear=0//[] init=1//0 db=1583/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecMarker_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tm-p,x-assigntemp-tm-p,x-round-tm-p,x-varwriteback-tm-p,x-evaluate-tm-p,x-recref-tm-p,x-transfer-tm-p,x-clearinit-tm-p,mf,x-assign-tm-b,x-assigntemp-tm-b,x-round-tm-b,x-varwriteback-tm-b,x-evaluate-tm-b,x-recref-tm-b,x-transfer-tm-b,x-clearinit-tm-b,ml,x-assign-tm-a,x-assigntemp-tm-a,x-round-tm-a,x-varwriteback-tm-a,x-evaluate-tm-a,x-recref-tm-a,x-transfer-tm-a,x-clearinit-tm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1511/11;assigntemp-tm-p:r=tap rt=No ta=1 db=1521/11;round-tm-p:line=3.33 total=21/2 saved=10 db=1531/22;varwriteback-tm-p:r=wbp/11 db=1541/12;evaluate-tm-p:r=7/evp/12/3 ok=No db=1551/13;recref-tm-p:open=v1 set=rrp db=1561/11;transfer-tm-p:r=1/u1/20 db=1571/21;clearinit-tm-p:clear=0//[] init=1//0 db=1581/1;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1512/11;assigntemp-tm-b:r=tab rt=No ta=1 db=1522/11;round-tm-b:line=3.33 total=21/2 saved=10 db=1532/22;varwriteback-tm-b:r=wbb/11 db=1542/12;evaluate-tm-b:r=7/evb/12/3 ok=No db=1552/13;recref-tm-b:open=v1 set=rrb db=1562/11;transfer-tm-b:r=1/u1/20 db=1572/21;clearinit-tm-b:clear=0//[] init=1//0 db=1582/1;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1513/11;assigntemp-tm-a:r=taa rt=No ta=1 db=1523/11;round-tm-a:line=3.33 total=21/2 saved=10 db=1533/22;varwriteback-tm-a:r=wba/11 db=1543/12;evaluate-tm-a:r=7/eva/12/3 ok=No db=1553/13;recref-tm-a:open=v1 set=rra db=1563/11;transfer-tm-a:r=1/u1/20 db=1573/21;clearinit-tm-a:clear=0//[] init=1//0 db=1583/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecMarker_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tm-p,x-assigntemp-tm-p,x-round-tm-p,x-varwriteback-tm-p,x-evaluate-tm-p,x-recref-tm-p,x-transfer-tm-p,x-clearinit-tm-p,mf,x-assign-tm-b,x-assigntemp-tm-b,x-round-tm-b,x-varwriteback-tm-b,x-evaluate-tm-b,x-recref-tm-b,x-transfer-tm-b,x-clearinit-tm-b,mf,x-assign-tm-a,x-assigntemp-tm-a,x-round-tm-a,x-varwriteback-tm-a,x-evaluate-tm-a,x-recref-tm-a,x-transfer-tm-a,x-clearinit-tm-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1511/11;assigntemp-tm-p:r=tap rt=No ta=1 db=1521/11;round-tm-p:line=3.33 total=21/2 saved=10 db=1531/22;varwriteback-tm-p:r=wbp/11 db=1541/12;evaluate-tm-p:r=7/evp/12/3 ok=No db=1551/13;recref-tm-p:open=v1 set=rrp db=1561/11;transfer-tm-p:r=1/u1/20 db=1571/21;clearinit-tm-p:clear=0//[] init=1//0 db=1581/1;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1512/11;assigntemp-tm-b:r=tab rt=No ta=1 db=1522/11;round-tm-b:line=3.33 total=21/2 saved=10 db=1532/22;varwriteback-tm-b:r=wbb/11 db=1542/12;evaluate-tm-b:r=7/evb/12/3 ok=No db=1552/13;recref-tm-b:open=v1 set=rrb db=1562/11;transfer-tm-b:r=1/u1/20 db=1572/21;clearinit-tm-b:clear=0//[] init=1//0 db=1582/1;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1513/11;assigntemp-tm-a:r=taa rt=No ta=1 db=1523/11;round-tm-a:line=3.33 total=21/2 saved=10 db=1533/22;varwriteback-tm-a:r=wba/11 db=1543/12;evaluate-tm-a:r=7/eva/12/3 ok=No db=1553/13;recref-tm-a:open=v1 set=rra db=1563/11;transfer-tm-a:r=1/u1/20 db=1573/21;clearinit-tm-a:clear=0//[] init=1//0 db=1583/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_TableRecMarker_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tm-p,x-assigntemp-tm-p,x-round-tm-p,x-varwriteback-tm-p,x-evaluate-tm-p,x-recref-tm-p,x-transfer-tm-p,x-clearinit-tm-p,mf,x-assign-tm-b,x-assigntemp-tm-b,x-round-tm-b,x-varwriteback-tm-b,x-evaluate-tm-b,x-recref-tm-b,x-transfer-tm-b,x-clearinit-tm-b,ml,x-assign-tm-a,x-assigntemp-tm-a,x-round-tm-a,x-varwriteback-tm-a,x-evaluate-tm-a,x-recref-tm-a,x-transfer-tm-a,x-clearinit-tm-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=25 u=1;');
        Observer.Expect('write log', 'assign-tm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1511/11;assigntemp-tm-p:r=tap rt=No ta=1 db=1521/11;round-tm-p:line=3.33 total=21/2 saved=10 db=1531/22;varwriteback-tm-p:r=wbp/11 db=1541/12;evaluate-tm-p:r=7/evp/12/3 ok=No db=1551/13;recref-tm-p:open=v1 set=rrp db=1561/11;transfer-tm-p:r=1/u1/20 db=1571/21;clearinit-tm-p:clear=0//[] init=1//0 db=1581/1;assign-tm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1512/11;assigntemp-tm-b:r=tab rt=No ta=1 db=1522/11;round-tm-b:line=3.33 total=21/2 saved=10 db=1532/22;varwriteback-tm-b:r=wbb/11 db=1542/12;evaluate-tm-b:r=7/evb/12/3 ok=No db=1552/13;recref-tm-b:open=v1 set=rrb db=1562/11;transfer-tm-b:r=1/u1/20 db=1572/21;clearinit-tm-b:clear=0//[] init=1//0 db=1582/1;assign-tm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1513/11;assigntemp-tm-a:r=taa rt=No ta=1 db=1523/11;round-tm-a:line=3.33 total=21/2 saved=10 db=1533/22;varwriteback-tm-a:r=wba/11 db=1543/12;evaluate-tm-a:r=7/eva/12/3 ok=No db=1553/13;recref-tm-a:open=v1 set=rra db=1563/11;transfer-tm-a:r=1/u1/20 db=1573/21;clearinit-tm-a:clear=0//[] init=1//0 db=1583/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalMarker_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-gm-p,w-assigntemp-gm-p,w-round-gm-p,w-varwriteback-gm-p,w-evaluate-gm-p,w-recref-gm-p,w-transfer-gm-p,w-clearinit-gm-p,mf,w-assign-gm-b,w-assigntemp-gm-b,w-round-gm-b,w-varwriteback-gm-b,w-evaluate-gm-b,w-recref-gm-b,w-transfer-gm-b,w-clearinit-gm-b,mf,w-assign-gm-a,w-assigntemp-gm-a,w-round-gm-a,w-varwriteback-gm-a,w-evaluate-gm-a,w-recref-gm-a,w-transfer-gm-a,w-clearinit-gm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gm-p:r=tap rt=No ta=1;round-gm-p:line=3.33 total=20/2 saved=10;varwriteback-gm-p:r=wbp/11;evaluate-gm-p:r=7/evp/12/3 ok=No;recref-gm-p:open=v1 set=rrp;transfer-gm-p:r=1/u1/20;clearinit-gm-p:clear=0//[] init=1//0;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gm-b:r=tab rt=No ta=1;round-gm-b:line=3.33 total=20/2 saved=10;varwriteback-gm-b:r=wbb/11;evaluate-gm-b:r=7/evb/12/3 ok=No;recref-gm-b:open=v1 set=rrb;transfer-gm-b:r=1/u1/20;clearinit-gm-b:clear=0//[] init=1//0;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gm-a:r=taa rt=No ta=1;round-gm-a:line=3.33 total=20/2 saved=10;varwriteback-gm-a:r=wba/11;evaluate-gm-a:r=7/eva/12/3 ok=No;recref-gm-a:open=v1 set=rra;transfer-gm-a:r=1/u1/20;clearinit-gm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalMarker_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-gm-p,w-assigntemp-gm-p,w-round-gm-p,w-varwriteback-gm-p,w-evaluate-gm-p,w-recref-gm-p,w-transfer-gm-p,w-clearinit-gm-p,mf,w-assign-gm-b,w-assigntemp-gm-b,w-round-gm-b,w-varwriteback-gm-b,w-evaluate-gm-b,w-recref-gm-b,w-transfer-gm-b,w-clearinit-gm-b,ml,w-assign-gm-a,w-assigntemp-gm-a,w-round-gm-a,w-varwriteback-gm-a,w-evaluate-gm-a,w-recref-gm-a,w-transfer-gm-a,w-clearinit-gm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gm-p:r=tap rt=No ta=1;round-gm-p:line=3.33 total=20/2 saved=10;varwriteback-gm-p:r=wbp/11;evaluate-gm-p:r=7/evp/12/3 ok=No;recref-gm-p:open=v1 set=rrp;transfer-gm-p:r=1/u1/20;clearinit-gm-p:clear=0//[] init=1//0;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gm-b:r=tab rt=No ta=1;round-gm-b:line=3.33 total=20/2 saved=10;varwriteback-gm-b:r=wbb/11;evaluate-gm-b:r=7/evb/12/3 ok=No;recref-gm-b:open=v1 set=rrb;transfer-gm-b:r=1/u1/20;clearinit-gm-b:clear=0//[] init=1//0;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gm-a:r=taa rt=No ta=1;round-gm-a:line=3.33 total=20/2 saved=10;varwriteback-gm-a:r=wba/11;evaluate-gm-a:r=7/eva/12/3 ok=No;recref-gm-a:open=v1 set=rra;transfer-gm-a:r=1/u1/20;clearinit-gm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalMarker_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-gm-p,w-assigntemp-gm-p,w-round-gm-p,w-varwriteback-gm-p,w-evaluate-gm-p,w-recref-gm-p,w-transfer-gm-p,w-clearinit-gm-p,mf,w-assign-gm-b,w-assigntemp-gm-b,w-round-gm-b,w-varwriteback-gm-b,w-evaluate-gm-b,w-recref-gm-b,w-transfer-gm-b,w-clearinit-gm-b,mf,w-assign-gm-a,w-assigntemp-gm-a,w-round-gm-a,w-varwriteback-gm-a,w-evaluate-gm-a,w-recref-gm-a,w-transfer-gm-a,w-clearinit-gm-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gm-p:r=tap rt=No ta=1;round-gm-p:line=3.33 total=20/2 saved=10;varwriteback-gm-p:r=wbp/11;evaluate-gm-p:r=7/evp/12/3 ok=No;recref-gm-p:open=v1 set=rrp;transfer-gm-p:r=1/u1/20;clearinit-gm-p:clear=0//[] init=1//0;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gm-b:r=tab rt=No ta=1;round-gm-b:line=3.33 total=20/2 saved=10;varwriteback-gm-b:r=wbb/11;evaluate-gm-b:r=7/evb/12/3 ok=No;recref-gm-b:open=v1 set=rrb;transfer-gm-b:r=1/u1/20;clearinit-gm-b:clear=0//[] init=1//0;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gm-a:r=taa rt=No ta=1;round-gm-a:line=3.33 total=20/2 saved=10;varwriteback-gm-a:r=wba/11;evaluate-gm-a:r=7/eva/12/3 ok=No;recref-gm-a:open=v1 set=rra;transfer-gm-a:r=1/u1/20;clearinit-gm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalMarker_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-gm-p,w-assigntemp-gm-p,w-round-gm-p,w-varwriteback-gm-p,w-evaluate-gm-p,w-recref-gm-p,w-transfer-gm-p,w-clearinit-gm-p,mf,w-assign-gm-b,w-assigntemp-gm-b,w-round-gm-b,w-varwriteback-gm-b,w-evaluate-gm-b,w-recref-gm-b,w-transfer-gm-b,w-clearinit-gm-b,ml,w-assign-gm-a,w-assigntemp-gm-a,w-round-gm-a,w-varwriteback-gm-a,w-evaluate-gm-a,w-recref-gm-a,w-transfer-gm-a,w-clearinit-gm-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gm-p:r=tap rt=No ta=1;round-gm-p:line=3.33 total=20/2 saved=10;varwriteback-gm-p:r=wbp/11;evaluate-gm-p:r=7/evp/12/3 ok=No;recref-gm-p:open=v1 set=rrp;transfer-gm-p:r=1/u1/20;clearinit-gm-p:clear=0//[] init=1//0;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gm-b:r=tab rt=No ta=1;round-gm-b:line=3.33 total=20/2 saved=10;varwriteback-gm-b:r=wbb/11;evaluate-gm-b:r=7/evb/12/3 ok=No;recref-gm-b:open=v1 set=rrb;transfer-gm-b:r=1/u1/20;clearinit-gm-b:clear=0//[] init=1//0;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gm-a:r=taa rt=No ta=1;round-gm-a:line=3.33 total=20/2 saved=10;varwriteback-gm-a:r=wba/11;evaluate-gm-a:r=7/eva/12/3 ok=No;recref-gm-a:open=v1 set=rra;transfer-gm-a:r=1/u1/20;clearinit-gm-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalMarker_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-gm-p,x-assigntemp-gm-p,x-round-gm-p,x-varwriteback-gm-p,x-evaluate-gm-p,x-recref-gm-p,x-transfer-gm-p,x-clearinit-gm-p,mf,x-assign-gm-b,x-assigntemp-gm-b,x-round-gm-b,x-varwriteback-gm-b,x-evaluate-gm-b,x-recref-gm-b,x-transfer-gm-b,x-clearinit-gm-b,mf,x-assign-gm-a,x-assigntemp-gm-a,x-round-gm-a,x-varwriteback-gm-a,x-evaluate-gm-a,x-recref-gm-a,x-transfer-gm-a,x-clearinit-gm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1611/11;assigntemp-gm-p:r=tap rt=No ta=1 db=1621/11;round-gm-p:line=3.33 total=21/2 saved=10 db=1631/22;varwriteback-gm-p:r=wbp/11 db=1641/12;evaluate-gm-p:r=7/evp/12/3 ok=No db=1651/13;recref-gm-p:open=v1 set=rrp db=1661/11;transfer-gm-p:r=1/u1/20 db=1671/21;clearinit-gm-p:clear=0//[] init=1//0 db=1681/1;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1612/11;assigntemp-gm-b:r=tab rt=No ta=1 db=1622/11;round-gm-b:line=3.33 total=21/2 saved=10 db=1632/22;varwriteback-gm-b:r=wbb/11 db=1642/12;evaluate-gm-b:r=7/evb/12/3 ok=No db=1652/13;recref-gm-b:open=v1 set=rrb db=1662/11;transfer-gm-b:r=1/u1/20 db=1672/21;clearinit-gm-b:clear=0//[] init=1//0 db=1682/1;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1613/11;assigntemp-gm-a:r=taa rt=No ta=1 db=1623/11;round-gm-a:line=3.33 total=21/2 saved=10 db=1633/22;varwriteback-gm-a:r=wba/11 db=1643/12;evaluate-gm-a:r=7/eva/12/3 ok=No db=1653/13;recref-gm-a:open=v1 set=rra db=1663/11;transfer-gm-a:r=1/u1/20 db=1673/21;clearinit-gm-a:clear=0//[] init=1//0 db=1683/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalMarker_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-gm-p,x-assigntemp-gm-p,x-round-gm-p,x-varwriteback-gm-p,x-evaluate-gm-p,x-recref-gm-p,x-transfer-gm-p,x-clearinit-gm-p,mf,x-assign-gm-b,x-assigntemp-gm-b,x-round-gm-b,x-varwriteback-gm-b,x-evaluate-gm-b,x-recref-gm-b,x-transfer-gm-b,x-clearinit-gm-b,ml,x-assign-gm-a,x-assigntemp-gm-a,x-round-gm-a,x-varwriteback-gm-a,x-evaluate-gm-a,x-recref-gm-a,x-transfer-gm-a,x-clearinit-gm-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1611/11;assigntemp-gm-p:r=tap rt=No ta=1 db=1621/11;round-gm-p:line=3.33 total=21/2 saved=10 db=1631/22;varwriteback-gm-p:r=wbp/11 db=1641/12;evaluate-gm-p:r=7/evp/12/3 ok=No db=1651/13;recref-gm-p:open=v1 set=rrp db=1661/11;transfer-gm-p:r=1/u1/20 db=1671/21;clearinit-gm-p:clear=0//[] init=1//0 db=1681/1;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1612/11;assigntemp-gm-b:r=tab rt=No ta=1 db=1622/11;round-gm-b:line=3.33 total=21/2 saved=10 db=1632/22;varwriteback-gm-b:r=wbb/11 db=1642/12;evaluate-gm-b:r=7/evb/12/3 ok=No db=1652/13;recref-gm-b:open=v1 set=rrb db=1662/11;transfer-gm-b:r=1/u1/20 db=1672/21;clearinit-gm-b:clear=0//[] init=1//0 db=1682/1;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1613/11;assigntemp-gm-a:r=taa rt=No ta=1 db=1623/11;round-gm-a:line=3.33 total=21/2 saved=10 db=1633/22;varwriteback-gm-a:r=wba/11 db=1643/12;evaluate-gm-a:r=7/eva/12/3 ok=No db=1653/13;recref-gm-a:open=v1 set=rra db=1663/11;transfer-gm-a:r=1/u1/20 db=1673/21;clearinit-gm-a:clear=0//[] init=1//0 db=1683/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalMarker_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-gm-p,x-assigntemp-gm-p,x-round-gm-p,x-varwriteback-gm-p,x-evaluate-gm-p,x-recref-gm-p,x-transfer-gm-p,x-clearinit-gm-p,mf,x-assign-gm-b,x-assigntemp-gm-b,x-round-gm-b,x-varwriteback-gm-b,x-evaluate-gm-b,x-recref-gm-b,x-transfer-gm-b,x-clearinit-gm-b,mf,x-assign-gm-a,x-assigntemp-gm-a,x-round-gm-a,x-varwriteback-gm-a,x-evaluate-gm-a,x-recref-gm-a,x-transfer-gm-a,x-clearinit-gm-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1611/11;assigntemp-gm-p:r=tap rt=No ta=1 db=1621/11;round-gm-p:line=3.33 total=21/2 saved=10 db=1631/22;varwriteback-gm-p:r=wbp/11 db=1641/12;evaluate-gm-p:r=7/evp/12/3 ok=No db=1651/13;recref-gm-p:open=v1 set=rrp db=1661/11;transfer-gm-p:r=1/u1/20 db=1671/21;clearinit-gm-p:clear=0//[] init=1//0 db=1681/1;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1612/11;assigntemp-gm-b:r=tab rt=No ta=1 db=1622/11;round-gm-b:line=3.33 total=21/2 saved=10 db=1632/22;varwriteback-gm-b:r=wbb/11 db=1642/12;evaluate-gm-b:r=7/evb/12/3 ok=No db=1652/13;recref-gm-b:open=v1 set=rrb db=1662/11;transfer-gm-b:r=1/u1/20 db=1672/21;clearinit-gm-b:clear=0//[] init=1//0 db=1682/1;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1613/11;assigntemp-gm-a:r=taa rt=No ta=1 db=1623/11;round-gm-a:line=3.33 total=21/2 saved=10 db=1633/22;varwriteback-gm-a:r=wba/11 db=1643/12;evaluate-gm-a:r=7/eva/12/3 ok=No db=1653/13;recref-gm-a:open=v1 set=rra db=1663/11;transfer-gm-a:r=1/u1/20 db=1673/21;clearinit-gm-a:clear=0//[] init=1//0 db=1683/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalMarker_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-gm-p,x-assigntemp-gm-p,x-round-gm-p,x-varwriteback-gm-p,x-evaluate-gm-p,x-recref-gm-p,x-transfer-gm-p,x-clearinit-gm-p,mf,x-assign-gm-b,x-assigntemp-gm-b,x-round-gm-b,x-varwriteback-gm-b,x-evaluate-gm-b,x-recref-gm-b,x-transfer-gm-b,x-clearinit-gm-b,ml,x-assign-gm-a,x-assigntemp-gm-a,x-round-gm-a,x-varwriteback-gm-a,x-evaluate-gm-a,x-recref-gm-a,x-transfer-gm-a,x-clearinit-gm-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=25 u=1;');
        Observer.Expect('write log', 'assign-gm-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1611/11;assigntemp-gm-p:r=tap rt=No ta=1 db=1621/11;round-gm-p:line=3.33 total=21/2 saved=10 db=1631/22;varwriteback-gm-p:r=wbp/11 db=1641/12;evaluate-gm-p:r=7/evp/12/3 ok=No db=1651/13;recref-gm-p:open=v1 set=rrp db=1661/11;transfer-gm-p:r=1/u1/20 db=1671/21;clearinit-gm-p:clear=0//[] init=1//0 db=1681/1;assign-gm-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1612/11;assigntemp-gm-b:r=tab rt=No ta=1 db=1622/11;round-gm-b:line=3.33 total=21/2 saved=10 db=1632/22;varwriteback-gm-b:r=wbb/11 db=1642/12;evaluate-gm-b:r=7/evb/12/3 ok=No db=1652/13;recref-gm-b:open=v1 set=rrb db=1662/11;transfer-gm-b:r=1/u1/20 db=1672/21;clearinit-gm-b:clear=0//[] init=1//0 db=1682/1;assign-gm-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1613/11;assigntemp-gm-a:r=taa rt=No ta=1 db=1623/11;round-gm-a:line=3.33 total=21/2 saved=10 db=1633/22;varwriteback-gm-a:r=wba/11 db=1643/12;evaluate-gm-a:r=7/eva/12/3 ok=No db=1653/13;recref-gm-a:open=v1 set=rra db=1663/11;transfer-gm-a:r=1/u1/20 db=1673/21;clearinit-gm-a:clear=0//[] init=1//0 db=1683/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalV_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-gv-p,w-assigntemp-gv-p,w-round-gv-p,w-varwriteback-gv-p,w-evaluate-gv-p,w-recref-gv-p,w-transfer-gv-p,w-clearinit-gv-p,mf,w-assign-gv-b,w-assigntemp-gv-b,w-round-gv-b,w-varwriteback-gv-b,w-evaluate-gv-b,w-recref-gv-b,w-transfer-gv-b,w-clearinit-gv-b,mf,w-assign-gv-a,w-assigntemp-gv-a,w-round-gv-a,w-varwriteback-gv-a,w-evaluate-gv-a,w-recref-gv-a,w-transfer-gv-a,w-clearinit-gv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gv-p:r=tap rt=No ta=1;round-gv-p:line=3.33 total=20/2 saved=10;varwriteback-gv-p:r=wbp/11;evaluate-gv-p:r=7/evp/12/3 ok=No;recref-gv-p:open=v1 set=rrp;transfer-gv-p:r=1/u1/20;clearinit-gv-p:clear=0//[] init=1//0;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gv-b:r=tab rt=No ta=1;round-gv-b:line=3.33 total=20/2 saved=10;varwriteback-gv-b:r=wbb/11;evaluate-gv-b:r=7/evb/12/3 ok=No;recref-gv-b:open=v1 set=rrb;transfer-gv-b:r=1/u1/20;clearinit-gv-b:clear=0//[] init=1//0;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gv-a:r=taa rt=No ta=1;round-gv-a:line=3.33 total=20/2 saved=10;varwriteback-gv-a:r=wba/11;evaluate-gv-a:r=7/eva/12/3 ok=No;recref-gv-a:open=v1 set=rra;transfer-gv-a:r=1/u1/20;clearinit-gv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalV_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-gv-p,w-assigntemp-gv-p,w-round-gv-p,w-varwriteback-gv-p,w-evaluate-gv-p,w-recref-gv-p,w-transfer-gv-p,w-clearinit-gv-p,mf,w-assign-gv-b,w-assigntemp-gv-b,w-round-gv-b,w-varwriteback-gv-b,w-evaluate-gv-b,w-recref-gv-b,w-transfer-gv-b,w-clearinit-gv-b,ml,w-assign-gv-a,w-assigntemp-gv-a,w-round-gv-a,w-varwriteback-gv-a,w-evaluate-gv-a,w-recref-gv-a,w-transfer-gv-a,w-clearinit-gv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gv-p:r=tap rt=No ta=1;round-gv-p:line=3.33 total=20/2 saved=10;varwriteback-gv-p:r=wbp/11;evaluate-gv-p:r=7/evp/12/3 ok=No;recref-gv-p:open=v1 set=rrp;transfer-gv-p:r=1/u1/20;clearinit-gv-p:clear=0//[] init=1//0;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gv-b:r=tab rt=No ta=1;round-gv-b:line=3.33 total=20/2 saved=10;varwriteback-gv-b:r=wbb/11;evaluate-gv-b:r=7/evb/12/3 ok=No;recref-gv-b:open=v1 set=rrb;transfer-gv-b:r=1/u1/20;clearinit-gv-b:clear=0//[] init=1//0;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gv-a:r=taa rt=No ta=1;round-gv-a:line=3.33 total=20/2 saved=10;varwriteback-gv-a:r=wba/11;evaluate-gv-a:r=7/eva/12/3 ok=No;recref-gv-a:open=v1 set=rra;transfer-gv-a:r=1/u1/20;clearinit-gv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalV_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-gv-p,w-assigntemp-gv-p,w-round-gv-p,w-varwriteback-gv-p,w-evaluate-gv-p,w-recref-gv-p,w-transfer-gv-p,w-clearinit-gv-p,mf,w-assign-gv-b,w-assigntemp-gv-b,w-round-gv-b,w-varwriteback-gv-b,w-evaluate-gv-b,w-recref-gv-b,w-transfer-gv-b,w-clearinit-gv-b,mf,w-assign-gv-a,w-assigntemp-gv-a,w-round-gv-a,w-varwriteback-gv-a,w-evaluate-gv-a,w-recref-gv-a,w-transfer-gv-a,w-clearinit-gv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gv-p:r=tap rt=No ta=1;round-gv-p:line=3.33 total=20/2 saved=10;varwriteback-gv-p:r=wbp/11;evaluate-gv-p:r=7/evp/12/3 ok=No;recref-gv-p:open=v1 set=rrp;transfer-gv-p:r=1/u1/20;clearinit-gv-p:clear=0//[] init=1//0;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gv-b:r=tab rt=No ta=1;round-gv-b:line=3.33 total=20/2 saved=10;varwriteback-gv-b:r=wbb/11;evaluate-gv-b:r=7/evb/12/3 ok=No;recref-gv-b:open=v1 set=rrb;transfer-gv-b:r=1/u1/20;clearinit-gv-b:clear=0//[] init=1//0;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gv-a:r=taa rt=No ta=1;round-gv-a:line=3.33 total=20/2 saved=10;varwriteback-gv-a:r=wba/11;evaluate-gv-a:r=7/eva/12/3 ok=No;recref-gv-a:open=v1 set=rra;transfer-gv-a:r=1/u1/20;clearinit-gv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalV_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-gv-p,w-assigntemp-gv-p,w-round-gv-p,w-varwriteback-gv-p,w-evaluate-gv-p,w-recref-gv-p,w-transfer-gv-p,w-clearinit-gv-p,mf,w-assign-gv-b,w-assigntemp-gv-b,w-round-gv-b,w-varwriteback-gv-b,w-evaluate-gv-b,w-recref-gv-b,w-transfer-gv-b,w-clearinit-gv-b,ml,w-assign-gv-a,w-assigntemp-gv-a,w-round-gv-a,w-varwriteback-gv-a,w-evaluate-gv-a,w-recref-gv-a,w-transfer-gv-a,w-clearinit-gv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gv-p:r=tap rt=No ta=1;round-gv-p:line=3.33 total=20/2 saved=10;varwriteback-gv-p:r=wbp/11;evaluate-gv-p:r=7/evp/12/3 ok=No;recref-gv-p:open=v1 set=rrp;transfer-gv-p:r=1/u1/20;clearinit-gv-p:clear=0//[] init=1//0;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gv-b:r=tab rt=No ta=1;round-gv-b:line=3.33 total=20/2 saved=10;varwriteback-gv-b:r=wbb/11;evaluate-gv-b:r=7/evb/12/3 ok=No;recref-gv-b:open=v1 set=rrb;transfer-gv-b:r=1/u1/20;clearinit-gv-b:clear=0//[] init=1//0;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gv-a:r=taa rt=No ta=1;round-gv-a:line=3.33 total=20/2 saved=10;varwriteback-gv-a:r=wba/11;evaluate-gv-a:r=7/eva/12/3 ok=No;recref-gv-a:open=v1 set=rra;transfer-gv-a:r=1/u1/20;clearinit-gv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalV_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-gv-p,x-assigntemp-gv-p,x-round-gv-p,x-varwriteback-gv-p,x-evaluate-gv-p,x-recref-gv-p,x-transfer-gv-p,x-clearinit-gv-p,mf,x-assign-gv-b,x-assigntemp-gv-b,x-round-gv-b,x-varwriteback-gv-b,x-evaluate-gv-b,x-recref-gv-b,x-transfer-gv-b,x-clearinit-gv-b,mf,x-assign-gv-a,x-assigntemp-gv-a,x-round-gv-a,x-varwriteback-gv-a,x-evaluate-gv-a,x-recref-gv-a,x-transfer-gv-a,x-clearinit-gv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1711/11;assigntemp-gv-p:r=tap rt=No ta=1 db=1721/11;round-gv-p:line=3.33 total=21/2 saved=10 db=1731/22;varwriteback-gv-p:r=wbp/11 db=1741/12;evaluate-gv-p:r=7/evp/12/3 ok=No db=1751/13;recref-gv-p:open=v1 set=rrp db=1761/11;transfer-gv-p:r=1/u1/20 db=1771/21;clearinit-gv-p:clear=0//[] init=1//0 db=1781/1;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1712/11;assigntemp-gv-b:r=tab rt=No ta=1 db=1722/11;round-gv-b:line=3.33 total=21/2 saved=10 db=1732/22;varwriteback-gv-b:r=wbb/11 db=1742/12;evaluate-gv-b:r=7/evb/12/3 ok=No db=1752/13;recref-gv-b:open=v1 set=rrb db=1762/11;transfer-gv-b:r=1/u1/20 db=1772/21;clearinit-gv-b:clear=0//[] init=1//0 db=1782/1;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1713/11;assigntemp-gv-a:r=taa rt=No ta=1 db=1723/11;round-gv-a:line=3.33 total=21/2 saved=10 db=1733/22;varwriteback-gv-a:r=wba/11 db=1743/12;evaluate-gv-a:r=7/eva/12/3 ok=No db=1753/13;recref-gv-a:open=v1 set=rra db=1763/11;transfer-gv-a:r=1/u1/20 db=1773/21;clearinit-gv-a:clear=0//[] init=1//0 db=1783/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalV_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-gv-p,x-assigntemp-gv-p,x-round-gv-p,x-varwriteback-gv-p,x-evaluate-gv-p,x-recref-gv-p,x-transfer-gv-p,x-clearinit-gv-p,mf,x-assign-gv-b,x-assigntemp-gv-b,x-round-gv-b,x-varwriteback-gv-b,x-evaluate-gv-b,x-recref-gv-b,x-transfer-gv-b,x-clearinit-gv-b,ml,x-assign-gv-a,x-assigntemp-gv-a,x-round-gv-a,x-varwriteback-gv-a,x-evaluate-gv-a,x-recref-gv-a,x-transfer-gv-a,x-clearinit-gv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1711/11;assigntemp-gv-p:r=tap rt=No ta=1 db=1721/11;round-gv-p:line=3.33 total=21/2 saved=10 db=1731/22;varwriteback-gv-p:r=wbp/11 db=1741/12;evaluate-gv-p:r=7/evp/12/3 ok=No db=1751/13;recref-gv-p:open=v1 set=rrp db=1761/11;transfer-gv-p:r=1/u1/20 db=1771/21;clearinit-gv-p:clear=0//[] init=1//0 db=1781/1;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1712/11;assigntemp-gv-b:r=tab rt=No ta=1 db=1722/11;round-gv-b:line=3.33 total=21/2 saved=10 db=1732/22;varwriteback-gv-b:r=wbb/11 db=1742/12;evaluate-gv-b:r=7/evb/12/3 ok=No db=1752/13;recref-gv-b:open=v1 set=rrb db=1762/11;transfer-gv-b:r=1/u1/20 db=1772/21;clearinit-gv-b:clear=0//[] init=1//0 db=1782/1;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1713/11;assigntemp-gv-a:r=taa rt=No ta=1 db=1723/11;round-gv-a:line=3.33 total=21/2 saved=10 db=1733/22;varwriteback-gv-a:r=wba/11 db=1743/12;evaluate-gv-a:r=7/eva/12/3 ok=No db=1753/13;recref-gv-a:open=v1 set=rra db=1763/11;transfer-gv-a:r=1/u1/20 db=1773/21;clearinit-gv-a:clear=0//[] init=1//0 db=1783/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalV_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-gv-p,x-assigntemp-gv-p,x-round-gv-p,x-varwriteback-gv-p,x-evaluate-gv-p,x-recref-gv-p,x-transfer-gv-p,x-clearinit-gv-p,mf,x-assign-gv-b,x-assigntemp-gv-b,x-round-gv-b,x-varwriteback-gv-b,x-evaluate-gv-b,x-recref-gv-b,x-transfer-gv-b,x-clearinit-gv-b,mf,x-assign-gv-a,x-assigntemp-gv-a,x-round-gv-a,x-varwriteback-gv-a,x-evaluate-gv-a,x-recref-gv-a,x-transfer-gv-a,x-clearinit-gv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1711/11;assigntemp-gv-p:r=tap rt=No ta=1 db=1721/11;round-gv-p:line=3.33 total=21/2 saved=10 db=1731/22;varwriteback-gv-p:r=wbp/11 db=1741/12;evaluate-gv-p:r=7/evp/12/3 ok=No db=1751/13;recref-gv-p:open=v1 set=rrp db=1761/11;transfer-gv-p:r=1/u1/20 db=1771/21;clearinit-gv-p:clear=0//[] init=1//0 db=1781/1;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1712/11;assigntemp-gv-b:r=tab rt=No ta=1 db=1722/11;round-gv-b:line=3.33 total=21/2 saved=10 db=1732/22;varwriteback-gv-b:r=wbb/11 db=1742/12;evaluate-gv-b:r=7/evb/12/3 ok=No db=1752/13;recref-gv-b:open=v1 set=rrb db=1762/11;transfer-gv-b:r=1/u1/20 db=1772/21;clearinit-gv-b:clear=0//[] init=1//0 db=1782/1;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1713/11;assigntemp-gv-a:r=taa rt=No ta=1 db=1723/11;round-gv-a:line=3.33 total=21/2 saved=10 db=1733/22;varwriteback-gv-a:r=wba/11 db=1743/12;evaluate-gv-a:r=7/eva/12/3 ok=No db=1753/13;recref-gv-a:open=v1 set=rra db=1763/11;transfer-gv-a:r=1/u1/20 db=1773/21;clearinit-gv-a:clear=0//[] init=1//0 db=1783/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalV_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-gv-p,x-assigntemp-gv-p,x-round-gv-p,x-varwriteback-gv-p,x-evaluate-gv-p,x-recref-gv-p,x-transfer-gv-p,x-clearinit-gv-p,mf,x-assign-gv-b,x-assigntemp-gv-b,x-round-gv-b,x-varwriteback-gv-b,x-evaluate-gv-b,x-recref-gv-b,x-transfer-gv-b,x-clearinit-gv-b,ml,x-assign-gv-a,x-assigntemp-gv-a,x-round-gv-a,x-varwriteback-gv-a,x-evaluate-gv-a,x-recref-gv-a,x-transfer-gv-a,x-clearinit-gv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=25 u=1;');
        Observer.Expect('write log', 'assign-gv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1711/11;assigntemp-gv-p:r=tap rt=No ta=1 db=1721/11;round-gv-p:line=3.33 total=21/2 saved=10 db=1731/22;varwriteback-gv-p:r=wbp/11 db=1741/12;evaluate-gv-p:r=7/evp/12/3 ok=No db=1751/13;recref-gv-p:open=v1 set=rrp db=1761/11;transfer-gv-p:r=1/u1/20 db=1771/21;clearinit-gv-p:clear=0//[] init=1//0 db=1781/1;assign-gv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1712/11;assigntemp-gv-b:r=tab rt=No ta=1 db=1722/11;round-gv-b:line=3.33 total=21/2 saved=10 db=1732/22;varwriteback-gv-b:r=wbb/11 db=1742/12;evaluate-gv-b:r=7/evb/12/3 ok=No db=1752/13;recref-gv-b:open=v1 set=rrb db=1762/11;transfer-gv-b:r=1/u1/20 db=1772/21;clearinit-gv-b:clear=0//[] init=1//0 db=1782/1;assign-gv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1713/11;assigntemp-gv-a:r=taa rt=No ta=1 db=1723/11;round-gv-a:line=3.33 total=21/2 saved=10 db=1733/22;varwriteback-gv-a:r=wba/11 db=1743/12;evaluate-gv-a:r=7/eva/12/3 ok=No db=1753/13;recref-gv-a:open=v1 set=rra db=1763/11;transfer-gv-a:r=1/u1/20 db=1773/21;clearinit-gv-a:clear=0//[] init=1//0 db=1783/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalU_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-gu-p,w-assigntemp-gu-p,w-round-gu-p,w-varwriteback-gu-p,w-evaluate-gu-p,w-recref-gu-p,w-transfer-gu-p,w-clearinit-gu-p,mf,w-assign-gu-b,w-assigntemp-gu-b,w-round-gu-b,w-varwriteback-gu-b,w-evaluate-gu-b,w-recref-gu-b,w-transfer-gu-b,w-clearinit-gu-b,mf,w-assign-gu-a,w-assigntemp-gu-a,w-round-gu-a,w-varwriteback-gu-a,w-evaluate-gu-a,w-recref-gu-a,w-transfer-gu-a,w-clearinit-gu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gu-p:r=tap rt=No ta=1;round-gu-p:line=6.67 total=40/2 saved=20;varwriteback-gu-p:r=wbp/21;evaluate-gu-p:r=7/evp/12/3 ok=No;recref-gu-p:open=u1 set=rrp;transfer-gu-p:r=1/v1/10;clearinit-gu-p:clear=0//[] init=1//0;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gu-b:r=tab rt=No ta=1;round-gu-b:line=6.67 total=40/2 saved=20;varwriteback-gu-b:r=wbb/21;evaluate-gu-b:r=7/evb/12/3 ok=No;recref-gu-b:open=u1 set=rrb;transfer-gu-b:r=1/v1/10;clearinit-gu-b:clear=0//[] init=1//0;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gu-a:r=taa rt=No ta=1;round-gu-a:line=6.67 total=40/2 saved=20;varwriteback-gu-a:r=wba/21;evaluate-gu-a:r=7/eva/12/3 ok=No;recref-gu-a:open=u1 set=rra;transfer-gu-a:r=1/v1/10;clearinit-gu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalU_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-gu-p,w-assigntemp-gu-p,w-round-gu-p,w-varwriteback-gu-p,w-evaluate-gu-p,w-recref-gu-p,w-transfer-gu-p,w-clearinit-gu-p,mf,w-assign-gu-b,w-assigntemp-gu-b,w-round-gu-b,w-varwriteback-gu-b,w-evaluate-gu-b,w-recref-gu-b,w-transfer-gu-b,w-clearinit-gu-b,ml,w-assign-gu-a,w-assigntemp-gu-a,w-round-gu-a,w-varwriteback-gu-a,w-evaluate-gu-a,w-recref-gu-a,w-transfer-gu-a,w-clearinit-gu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gu-p:r=tap rt=No ta=1;round-gu-p:line=6.67 total=40/2 saved=20;varwriteback-gu-p:r=wbp/21;evaluate-gu-p:r=7/evp/12/3 ok=No;recref-gu-p:open=u1 set=rrp;transfer-gu-p:r=1/v1/10;clearinit-gu-p:clear=0//[] init=1//0;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gu-b:r=tab rt=No ta=1;round-gu-b:line=6.67 total=40/2 saved=20;varwriteback-gu-b:r=wbb/21;evaluate-gu-b:r=7/evb/12/3 ok=No;recref-gu-b:open=u1 set=rrb;transfer-gu-b:r=1/v1/10;clearinit-gu-b:clear=0//[] init=1//0;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gu-a:r=taa rt=No ta=1;round-gu-a:line=6.67 total=40/2 saved=20;varwriteback-gu-a:r=wba/21;evaluate-gu-a:r=7/eva/12/3 ok=No;recref-gu-a:open=u1 set=rra;transfer-gu-a:r=1/v1/10;clearinit-gu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalU_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-gu-p,w-assigntemp-gu-p,w-round-gu-p,w-varwriteback-gu-p,w-evaluate-gu-p,w-recref-gu-p,w-transfer-gu-p,w-clearinit-gu-p,mf,w-assign-gu-b,w-assigntemp-gu-b,w-round-gu-b,w-varwriteback-gu-b,w-evaluate-gu-b,w-recref-gu-b,w-transfer-gu-b,w-clearinit-gu-b,mf,w-assign-gu-a,w-assigntemp-gu-a,w-round-gu-a,w-varwriteback-gu-a,w-evaluate-gu-a,w-recref-gu-a,w-transfer-gu-a,w-clearinit-gu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gu-p:r=tap rt=No ta=1;round-gu-p:line=6.67 total=40/2 saved=20;varwriteback-gu-p:r=wbp/21;evaluate-gu-p:r=7/evp/12/3 ok=No;recref-gu-p:open=u1 set=rrp;transfer-gu-p:r=1/v1/10;clearinit-gu-p:clear=0//[] init=1//0;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gu-b:r=tab rt=No ta=1;round-gu-b:line=6.67 total=40/2 saved=20;varwriteback-gu-b:r=wbb/21;evaluate-gu-b:r=7/evb/12/3 ok=No;recref-gu-b:open=u1 set=rrb;transfer-gu-b:r=1/v1/10;clearinit-gu-b:clear=0//[] init=1//0;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gu-a:r=taa rt=No ta=1;round-gu-a:line=6.67 total=40/2 saved=20;varwriteback-gu-a:r=wba/21;evaluate-gu-a:r=7/eva/12/3 ok=No;recref-gu-a:open=u1 set=rra;transfer-gu-a:r=1/v1/10;clearinit-gu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalU_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-gu-p,w-assigntemp-gu-p,w-round-gu-p,w-varwriteback-gu-p,w-evaluate-gu-p,w-recref-gu-p,w-transfer-gu-p,w-clearinit-gu-p,mf,w-assign-gu-b,w-assigntemp-gu-b,w-round-gu-b,w-varwriteback-gu-b,w-evaluate-gu-b,w-recref-gu-b,w-transfer-gu-b,w-clearinit-gu-b,ml,w-assign-gu-a,w-assigntemp-gu-a,w-round-gu-a,w-varwriteback-gu-a,w-evaluate-gu-a,w-recref-gu-a,w-transfer-gu-a,w-clearinit-gu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-gu-p:r=tap rt=No ta=1;round-gu-p:line=6.67 total=40/2 saved=20;varwriteback-gu-p:r=wbp/21;evaluate-gu-p:r=7/evp/12/3 ok=No;recref-gu-p:open=u1 set=rrp;transfer-gu-p:r=1/v1/10;clearinit-gu-p:clear=0//[] init=1//0;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-gu-b:r=tab rt=No ta=1;round-gu-b:line=6.67 total=40/2 saved=20;varwriteback-gu-b:r=wbb/21;evaluate-gu-b:r=7/evb/12/3 ok=No;recref-gu-b:open=u1 set=rrb;transfer-gu-b:r=1/v1/10;clearinit-gu-b:clear=0//[] init=1//0;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-gu-a:r=taa rt=No ta=1;round-gu-a:line=6.67 total=40/2 saved=20;varwriteback-gu-a:r=wba/21;evaluate-gu-a:r=7/eva/12/3 ok=No;recref-gu-a:open=u1 set=rra;transfer-gu-a:r=1/v1/10;clearinit-gu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalU_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-gu-p,x-assigntemp-gu-p,x-round-gu-p,x-varwriteback-gu-p,x-evaluate-gu-p,x-recref-gu-p,x-transfer-gu-p,x-clearinit-gu-p,mf,x-assign-gu-b,x-assigntemp-gu-b,x-round-gu-b,x-varwriteback-gu-b,x-evaluate-gu-b,x-recref-gu-b,x-transfer-gu-b,x-clearinit-gu-b,mf,x-assign-gu-a,x-assigntemp-gu-a,x-round-gu-a,x-varwriteback-gu-a,x-evaluate-gu-a,x-recref-gu-a,x-transfer-gu-a,x-clearinit-gu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1811/21;assigntemp-gu-p:r=tap rt=No ta=1 db=1821/21;round-gu-p:line=6.67 total=41/2 saved=20 db=1831/42;varwriteback-gu-p:r=wbp/21 db=1841/22;evaluate-gu-p:r=7/evp/12/3 ok=No db=1851/13;recref-gu-p:open=u1 set=rrp db=1861/21;transfer-gu-p:r=1/v1/10 db=1871/11;clearinit-gu-p:clear=0//[] init=1//0 db=1881/1;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1812/21;assigntemp-gu-b:r=tab rt=No ta=1 db=1822/21;round-gu-b:line=6.67 total=41/2 saved=20 db=1832/42;varwriteback-gu-b:r=wbb/21 db=1842/22;evaluate-gu-b:r=7/evb/12/3 ok=No db=1852/13;recref-gu-b:open=u1 set=rrb db=1862/21;transfer-gu-b:r=1/v1/10 db=1872/11;clearinit-gu-b:clear=0//[] init=1//0 db=1882/1;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1813/21;assigntemp-gu-a:r=taa rt=No ta=1 db=1823/21;round-gu-a:line=6.67 total=41/2 saved=20 db=1833/42;varwriteback-gu-a:r=wba/21 db=1843/22;evaluate-gu-a:r=7/eva/12/3 ok=No db=1853/13;recref-gu-a:open=u1 set=rra db=1863/21;transfer-gu-a:r=1/v1/10 db=1873/11;clearinit-gu-a:clear=0//[] init=1//0 db=1883/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalU_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-gu-p,x-assigntemp-gu-p,x-round-gu-p,x-varwriteback-gu-p,x-evaluate-gu-p,x-recref-gu-p,x-transfer-gu-p,x-clearinit-gu-p,mf,x-assign-gu-b,x-assigntemp-gu-b,x-round-gu-b,x-varwriteback-gu-b,x-evaluate-gu-b,x-recref-gu-b,x-transfer-gu-b,x-clearinit-gu-b,ml,x-assign-gu-a,x-assigntemp-gu-a,x-round-gu-a,x-varwriteback-gu-a,x-evaluate-gu-a,x-recref-gu-a,x-transfer-gu-a,x-clearinit-gu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1811/21;assigntemp-gu-p:r=tap rt=No ta=1 db=1821/21;round-gu-p:line=6.67 total=41/2 saved=20 db=1831/42;varwriteback-gu-p:r=wbp/21 db=1841/22;evaluate-gu-p:r=7/evp/12/3 ok=No db=1851/13;recref-gu-p:open=u1 set=rrp db=1861/21;transfer-gu-p:r=1/v1/10 db=1871/11;clearinit-gu-p:clear=0//[] init=1//0 db=1881/1;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1812/21;assigntemp-gu-b:r=tab rt=No ta=1 db=1822/21;round-gu-b:line=6.67 total=41/2 saved=20 db=1832/42;varwriteback-gu-b:r=wbb/21 db=1842/22;evaluate-gu-b:r=7/evb/12/3 ok=No db=1852/13;recref-gu-b:open=u1 set=rrb db=1862/21;transfer-gu-b:r=1/v1/10 db=1872/11;clearinit-gu-b:clear=0//[] init=1//0 db=1882/1;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1813/21;assigntemp-gu-a:r=taa rt=No ta=1 db=1823/21;round-gu-a:line=6.67 total=41/2 saved=20 db=1833/42;varwriteback-gu-a:r=wba/21 db=1843/22;evaluate-gu-a:r=7/eva/12/3 ok=No db=1853/13;recref-gu-a:open=u1 set=rra db=1863/21;transfer-gu-a:r=1/v1/10 db=1873/11;clearinit-gu-a:clear=0//[] init=1//0 db=1883/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalU_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-gu-p,x-assigntemp-gu-p,x-round-gu-p,x-varwriteback-gu-p,x-evaluate-gu-p,x-recref-gu-p,x-transfer-gu-p,x-clearinit-gu-p,mf,x-assign-gu-b,x-assigntemp-gu-b,x-round-gu-b,x-varwriteback-gu-b,x-evaluate-gu-b,x-recref-gu-b,x-transfer-gu-b,x-clearinit-gu-b,mf,x-assign-gu-a,x-assigntemp-gu-a,x-round-gu-a,x-varwriteback-gu-a,x-evaluate-gu-a,x-recref-gu-a,x-transfer-gu-a,x-clearinit-gu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1811/21;assigntemp-gu-p:r=tap rt=No ta=1 db=1821/21;round-gu-p:line=6.67 total=41/2 saved=20 db=1831/42;varwriteback-gu-p:r=wbp/21 db=1841/22;evaluate-gu-p:r=7/evp/12/3 ok=No db=1851/13;recref-gu-p:open=u1 set=rrp db=1861/21;transfer-gu-p:r=1/v1/10 db=1871/11;clearinit-gu-p:clear=0//[] init=1//0 db=1881/1;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1812/21;assigntemp-gu-b:r=tab rt=No ta=1 db=1822/21;round-gu-b:line=6.67 total=41/2 saved=20 db=1832/42;varwriteback-gu-b:r=wbb/21 db=1842/22;evaluate-gu-b:r=7/evb/12/3 ok=No db=1852/13;recref-gu-b:open=u1 set=rrb db=1862/21;transfer-gu-b:r=1/v1/10 db=1872/11;clearinit-gu-b:clear=0//[] init=1//0 db=1882/1;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1813/21;assigntemp-gu-a:r=taa rt=No ta=1 db=1823/21;round-gu-a:line=6.67 total=41/2 saved=20 db=1833/42;varwriteback-gu-a:r=wba/21 db=1843/22;evaluate-gu-a:r=7/eva/12/3 ok=No db=1853/13;recref-gu-a:open=u1 set=rra db=1863/21;transfer-gu-a:r=1/v1/10 db=1873/11;clearinit-gu-a:clear=0//[] init=1//0 db=1883/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_GlobalU_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-gu-p,x-assigntemp-gu-p,x-round-gu-p,x-varwriteback-gu-p,x-evaluate-gu-p,x-recref-gu-p,x-transfer-gu-p,x-clearinit-gu-p,mf,x-assign-gu-b,x-assigntemp-gu-b,x-round-gu-b,x-varwriteback-gu-b,x-evaluate-gu-b,x-recref-gu-b,x-transfer-gu-b,x-clearinit-gu-b,ml,x-assign-gu-a,x-assigntemp-gu-a,x-round-gu-a,x-varwriteback-gu-a,x-evaluate-gu-a,x-recref-gu-a,x-transfer-gu-a,x-clearinit-gu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=25;');
        Observer.Expect('write log', 'assign-gu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1811/21;assigntemp-gu-p:r=tap rt=No ta=1 db=1821/21;round-gu-p:line=6.67 total=41/2 saved=20 db=1831/42;varwriteback-gu-p:r=wbp/21 db=1841/22;evaluate-gu-p:r=7/evp/12/3 ok=No db=1851/13;recref-gu-p:open=u1 set=rrp db=1861/21;transfer-gu-p:r=1/v1/10 db=1871/11;clearinit-gu-p:clear=0//[] init=1//0 db=1881/1;assign-gu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1812/21;assigntemp-gu-b:r=tab rt=No ta=1 db=1822/21;round-gu-b:line=6.67 total=41/2 saved=20 db=1832/42;varwriteback-gu-b:r=wbb/21 db=1842/22;evaluate-gu-b:r=7/evb/12/3 ok=No db=1852/13;recref-gu-b:open=u1 set=rrb db=1862/21;transfer-gu-b:r=1/v1/10 db=1872/11;clearinit-gu-b:clear=0//[] init=1//0 db=1882/1;assign-gu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=1813/21;assigntemp-gu-a:r=taa rt=No ta=1 db=1823/21;round-gu-a:line=6.67 total=41/2 saved=20 db=1833/42;varwriteback-gu-a:r=wba/21 db=1843/22;evaluate-gu-a:r=7/eva/12/3 ok=No db=1853/13;recref-gu-a:open=u1 set=rra db=1863/21;transfer-gu-a:r=1/v1/10 db=1873/11;clearinit-gu-a:clear=0//[] init=1//0 db=1883/1;');
        Observer.Expect('caller rows', 'after v=1 u=25');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=25 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalV_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-iv-p,w-assigntemp-iv-p,w-round-iv-p,w-varwriteback-iv-p,w-evaluate-iv-p,w-recref-iv-p,w-transfer-iv-p,w-clearinit-iv-p,mf,w-assign-iv-b,w-assigntemp-iv-b,w-round-iv-b,w-varwriteback-iv-b,w-evaluate-iv-b,w-recref-iv-b,w-transfer-iv-b,w-clearinit-iv-b,mf,w-assign-iv-a,w-assigntemp-iv-a,w-round-iv-a,w-varwriteback-iv-a,w-evaluate-iv-a,w-recref-iv-a,w-transfer-iv-a,w-clearinit-iv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iv-p:r=tap rt=No ta=1;round-iv-p:line=3.33 total=20/2 saved=10;varwriteback-iv-p:r=wbp/11;evaluate-iv-p:r=7/evp/12/3 ok=No;recref-iv-p:open=v1 set=rrp;transfer-iv-p:r=1/u1/20;clearinit-iv-p:clear=0//[] init=1//0;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iv-b:r=tab rt=No ta=1;round-iv-b:line=3.33 total=20/2 saved=10;varwriteback-iv-b:r=wbb/11;evaluate-iv-b:r=7/evb/12/3 ok=No;recref-iv-b:open=v1 set=rrb;transfer-iv-b:r=1/u1/20;clearinit-iv-b:clear=0//[] init=1//0;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iv-a:r=taa rt=No ta=1;round-iv-a:line=3.33 total=20/2 saved=10;varwriteback-iv-a:r=wba/11;evaluate-iv-a:r=7/eva/12/3 ok=No;recref-iv-a:open=v1 set=rra;transfer-iv-a:r=1/u1/20;clearinit-iv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalV_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-iv-p,w-assigntemp-iv-p,w-round-iv-p,w-varwriteback-iv-p,w-evaluate-iv-p,w-recref-iv-p,w-transfer-iv-p,w-clearinit-iv-p,mf,w-assign-iv-b,w-assigntemp-iv-b,w-round-iv-b,w-varwriteback-iv-b,w-evaluate-iv-b,w-recref-iv-b,w-transfer-iv-b,w-clearinit-iv-b,ml,w-assign-iv-a,w-assigntemp-iv-a,w-round-iv-a,w-varwriteback-iv-a,w-evaluate-iv-a,w-recref-iv-a,w-transfer-iv-a,w-clearinit-iv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iv-p:r=tap rt=No ta=1;round-iv-p:line=3.33 total=20/2 saved=10;varwriteback-iv-p:r=wbp/11;evaluate-iv-p:r=7/evp/12/3 ok=No;recref-iv-p:open=v1 set=rrp;transfer-iv-p:r=1/u1/20;clearinit-iv-p:clear=0//[] init=1//0;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iv-b:r=tab rt=No ta=1;round-iv-b:line=3.33 total=20/2 saved=10;varwriteback-iv-b:r=wbb/11;evaluate-iv-b:r=7/evb/12/3 ok=No;recref-iv-b:open=v1 set=rrb;transfer-iv-b:r=1/u1/20;clearinit-iv-b:clear=0//[] init=1//0;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iv-a:r=taa rt=No ta=1;round-iv-a:line=3.33 total=20/2 saved=10;varwriteback-iv-a:r=wba/11;evaluate-iv-a:r=7/eva/12/3 ok=No;recref-iv-a:open=v1 set=rra;transfer-iv-a:r=1/u1/20;clearinit-iv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalV_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-iv-p,w-assigntemp-iv-p,w-round-iv-p,w-varwriteback-iv-p,w-evaluate-iv-p,w-recref-iv-p,w-transfer-iv-p,w-clearinit-iv-p,mf,w-assign-iv-b,w-assigntemp-iv-b,w-round-iv-b,w-varwriteback-iv-b,w-evaluate-iv-b,w-recref-iv-b,w-transfer-iv-b,w-clearinit-iv-b,mf,w-assign-iv-a,w-assigntemp-iv-a,w-round-iv-a,w-varwriteback-iv-a,w-evaluate-iv-a,w-recref-iv-a,w-transfer-iv-a,w-clearinit-iv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iv-p:r=tap rt=No ta=1;round-iv-p:line=3.33 total=20/2 saved=10;varwriteback-iv-p:r=wbp/11;evaluate-iv-p:r=7/evp/12/3 ok=No;recref-iv-p:open=v1 set=rrp;transfer-iv-p:r=1/u1/20;clearinit-iv-p:clear=0//[] init=1//0;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iv-b:r=tab rt=No ta=1;round-iv-b:line=3.33 total=20/2 saved=10;varwriteback-iv-b:r=wbb/11;evaluate-iv-b:r=7/evb/12/3 ok=No;recref-iv-b:open=v1 set=rrb;transfer-iv-b:r=1/u1/20;clearinit-iv-b:clear=0//[] init=1//0;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iv-a:r=taa rt=No ta=1;round-iv-a:line=3.33 total=20/2 saved=10;varwriteback-iv-a:r=wba/11;evaluate-iv-a:r=7/eva/12/3 ok=No;recref-iv-a:open=v1 set=rra;transfer-iv-a:r=1/u1/20;clearinit-iv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalV_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-iv-p,w-assigntemp-iv-p,w-round-iv-p,w-varwriteback-iv-p,w-evaluate-iv-p,w-recref-iv-p,w-transfer-iv-p,w-clearinit-iv-p,mf,w-assign-iv-b,w-assigntemp-iv-b,w-round-iv-b,w-varwriteback-iv-b,w-evaluate-iv-b,w-recref-iv-b,w-transfer-iv-b,w-clearinit-iv-b,ml,w-assign-iv-a,w-assigntemp-iv-a,w-round-iv-a,w-varwriteback-iv-a,w-evaluate-iv-a,w-recref-iv-a,w-transfer-iv-a,w-clearinit-iv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iv-p:r=tap rt=No ta=1;round-iv-p:line=3.33 total=20/2 saved=10;varwriteback-iv-p:r=wbp/11;evaluate-iv-p:r=7/evp/12/3 ok=No;recref-iv-p:open=v1 set=rrp;transfer-iv-p:r=1/u1/20;clearinit-iv-p:clear=0//[] init=1//0;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iv-b:r=tab rt=No ta=1;round-iv-b:line=3.33 total=20/2 saved=10;varwriteback-iv-b:r=wbb/11;evaluate-iv-b:r=7/evb/12/3 ok=No;recref-iv-b:open=v1 set=rrb;transfer-iv-b:r=1/u1/20;clearinit-iv-b:clear=0//[] init=1//0;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iv-a:r=taa rt=No ta=1;round-iv-a:line=3.33 total=20/2 saved=10;varwriteback-iv-a:r=wba/11;evaluate-iv-a:r=7/eva/12/3 ok=No;recref-iv-a:open=v1 set=rra;transfer-iv-a:r=1/u1/20;clearinit-iv-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalV_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-iv-p,x-assigntemp-iv-p,x-round-iv-p,x-varwriteback-iv-p,x-evaluate-iv-p,x-recref-iv-p,x-transfer-iv-p,x-clearinit-iv-p,mf,x-assign-iv-b,x-assigntemp-iv-b,x-round-iv-b,x-varwriteback-iv-b,x-evaluate-iv-b,x-recref-iv-b,x-transfer-iv-b,x-clearinit-iv-b,mf,x-assign-iv-a,x-assigntemp-iv-a,x-round-iv-a,x-varwriteback-iv-a,x-evaluate-iv-a,x-recref-iv-a,x-transfer-iv-a,x-clearinit-iv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1911/11;assigntemp-iv-p:r=tap rt=No ta=1 db=1921/11;round-iv-p:line=3.33 total=21/2 saved=10 db=1931/22;varwriteback-iv-p:r=wbp/11 db=1941/12;evaluate-iv-p:r=7/evp/12/3 ok=No db=1951/13;recref-iv-p:open=v1 set=rrp db=1961/11;transfer-iv-p:r=1/u1/20 db=1971/21;clearinit-iv-p:clear=0//[] init=1//0 db=1981/1;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1912/11;assigntemp-iv-b:r=tab rt=No ta=1 db=1922/11;round-iv-b:line=3.33 total=21/2 saved=10 db=1932/22;varwriteback-iv-b:r=wbb/11 db=1942/12;evaluate-iv-b:r=7/evb/12/3 ok=No db=1952/13;recref-iv-b:open=v1 set=rrb db=1962/11;transfer-iv-b:r=1/u1/20 db=1972/21;clearinit-iv-b:clear=0//[] init=1//0 db=1982/1;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1913/11;assigntemp-iv-a:r=taa rt=No ta=1 db=1923/11;round-iv-a:line=3.33 total=21/2 saved=10 db=1933/22;varwriteback-iv-a:r=wba/11 db=1943/12;evaluate-iv-a:r=7/eva/12/3 ok=No db=1953/13;recref-iv-a:open=v1 set=rra db=1963/11;transfer-iv-a:r=1/u1/20 db=1973/21;clearinit-iv-a:clear=0//[] init=1//0 db=1983/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalV_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-iv-p,x-assigntemp-iv-p,x-round-iv-p,x-varwriteback-iv-p,x-evaluate-iv-p,x-recref-iv-p,x-transfer-iv-p,x-clearinit-iv-p,mf,x-assign-iv-b,x-assigntemp-iv-b,x-round-iv-b,x-varwriteback-iv-b,x-evaluate-iv-b,x-recref-iv-b,x-transfer-iv-b,x-clearinit-iv-b,ml,x-assign-iv-a,x-assigntemp-iv-a,x-round-iv-a,x-varwriteback-iv-a,x-evaluate-iv-a,x-recref-iv-a,x-transfer-iv-a,x-clearinit-iv-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1911/11;assigntemp-iv-p:r=tap rt=No ta=1 db=1921/11;round-iv-p:line=3.33 total=21/2 saved=10 db=1931/22;varwriteback-iv-p:r=wbp/11 db=1941/12;evaluate-iv-p:r=7/evp/12/3 ok=No db=1951/13;recref-iv-p:open=v1 set=rrp db=1961/11;transfer-iv-p:r=1/u1/20 db=1971/21;clearinit-iv-p:clear=0//[] init=1//0 db=1981/1;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1912/11;assigntemp-iv-b:r=tab rt=No ta=1 db=1922/11;round-iv-b:line=3.33 total=21/2 saved=10 db=1932/22;varwriteback-iv-b:r=wbb/11 db=1942/12;evaluate-iv-b:r=7/evb/12/3 ok=No db=1952/13;recref-iv-b:open=v1 set=rrb db=1962/11;transfer-iv-b:r=1/u1/20 db=1972/21;clearinit-iv-b:clear=0//[] init=1//0 db=1982/1;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1913/11;assigntemp-iv-a:r=taa rt=No ta=1 db=1923/11;round-iv-a:line=3.33 total=21/2 saved=10 db=1933/22;varwriteback-iv-a:r=wba/11 db=1943/12;evaluate-iv-a:r=7/eva/12/3 ok=No db=1953/13;recref-iv-a:open=v1 set=rra db=1963/11;transfer-iv-a:r=1/u1/20 db=1973/21;clearinit-iv-a:clear=0//[] init=1//0 db=1983/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalV_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-iv-p,x-assigntemp-iv-p,x-round-iv-p,x-varwriteback-iv-p,x-evaluate-iv-p,x-recref-iv-p,x-transfer-iv-p,x-clearinit-iv-p,mf,x-assign-iv-b,x-assigntemp-iv-b,x-round-iv-b,x-varwriteback-iv-b,x-evaluate-iv-b,x-recref-iv-b,x-transfer-iv-b,x-clearinit-iv-b,mf,x-assign-iv-a,x-assigntemp-iv-a,x-round-iv-a,x-varwriteback-iv-a,x-evaluate-iv-a,x-recref-iv-a,x-transfer-iv-a,x-clearinit-iv-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1911/11;assigntemp-iv-p:r=tap rt=No ta=1 db=1921/11;round-iv-p:line=3.33 total=21/2 saved=10 db=1931/22;varwriteback-iv-p:r=wbp/11 db=1941/12;evaluate-iv-p:r=7/evp/12/3 ok=No db=1951/13;recref-iv-p:open=v1 set=rrp db=1961/11;transfer-iv-p:r=1/u1/20 db=1971/21;clearinit-iv-p:clear=0//[] init=1//0 db=1981/1;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1912/11;assigntemp-iv-b:r=tab rt=No ta=1 db=1922/11;round-iv-b:line=3.33 total=21/2 saved=10 db=1932/22;varwriteback-iv-b:r=wbb/11 db=1942/12;evaluate-iv-b:r=7/evb/12/3 ok=No db=1952/13;recref-iv-b:open=v1 set=rrb db=1962/11;transfer-iv-b:r=1/u1/20 db=1972/21;clearinit-iv-b:clear=0//[] init=1//0 db=1982/1;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1913/11;assigntemp-iv-a:r=taa rt=No ta=1 db=1923/11;round-iv-a:line=3.33 total=21/2 saved=10 db=1933/22;varwriteback-iv-a:r=wba/11 db=1943/12;evaluate-iv-a:r=7/eva/12/3 ok=No db=1953/13;recref-iv-a:open=v1 set=rra db=1963/11;transfer-iv-a:r=1/u1/20 db=1973/21;clearinit-iv-a:clear=0//[] init=1//0 db=1983/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalV_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-iv-p,x-assigntemp-iv-p,x-round-iv-p,x-varwriteback-iv-p,x-evaluate-iv-p,x-recref-iv-p,x-transfer-iv-p,x-clearinit-iv-p,mf,x-assign-iv-b,x-assigntemp-iv-b,x-round-iv-b,x-varwriteback-iv-b,x-evaluate-iv-b,x-recref-iv-b,x-transfer-iv-b,x-clearinit-iv-b,ml,x-assign-iv-a,x-assigntemp-iv-a,x-round-iv-a,x-varwriteback-iv-a,x-evaluate-iv-a,x-recref-iv-a,x-transfer-iv-a,x-clearinit-iv-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=25 u=1;');
        Observer.Expect('write log', 'assign-iv-p:r=v1 o=asp rm=1 om=0 r2=asp gph=hdrp db=1911/11;assigntemp-iv-p:r=tap rt=No ta=1 db=1921/11;round-iv-p:line=3.33 total=21/2 saved=10 db=1931/22;varwriteback-iv-p:r=wbp/11 db=1941/12;evaluate-iv-p:r=7/evp/12/3 ok=No db=1951/13;recref-iv-p:open=v1 set=rrp db=1961/11;transfer-iv-p:r=1/u1/20 db=1971/21;clearinit-iv-p:clear=0//[] init=1//0 db=1981/1;assign-iv-b:r=v1 o=asb rm=1 om=0 r2=asb gph=hdrb db=1912/11;assigntemp-iv-b:r=tab rt=No ta=1 db=1922/11;round-iv-b:line=3.33 total=21/2 saved=10 db=1932/22;varwriteback-iv-b:r=wbb/11 db=1942/12;evaluate-iv-b:r=7/evb/12/3 ok=No db=1952/13;recref-iv-b:open=v1 set=rrb db=1962/11;transfer-iv-b:r=1/u1/20 db=1972/21;clearinit-iv-b:clear=0//[] init=1//0 db=1982/1;assign-iv-a:r=v1 o=asa rm=1 om=0 r2=asa gph=hdra db=1913/11;assigntemp-iv-a:r=taa rt=No ta=1 db=1923/11;round-iv-a:line=3.33 total=21/2 saved=10 db=1933/22;varwriteback-iv-a:r=wba/11 db=1943/12;evaluate-iv-a:r=7/eva/12/3 ok=No db=1953/13;recref-iv-a:open=v1 set=rra db=1963/11;transfer-iv-a:r=1/u1/20 db=1973/21;clearinit-iv-a:clear=0//[] init=1//0 db=1983/1;');
        Observer.Expect('caller rows', 'after v=25 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=25 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalU_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-iu-p,w-assigntemp-iu-p,w-round-iu-p,w-varwriteback-iu-p,w-evaluate-iu-p,w-recref-iu-p,w-transfer-iu-p,w-clearinit-iu-p,mf,w-assign-iu-b,w-assigntemp-iu-b,w-round-iu-b,w-varwriteback-iu-b,w-evaluate-iu-b,w-recref-iu-b,w-transfer-iu-b,w-clearinit-iu-b,mf,w-assign-iu-a,w-assigntemp-iu-a,w-round-iu-a,w-varwriteback-iu-a,w-evaluate-iu-a,w-recref-iu-a,w-transfer-iu-a,w-clearinit-iu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iu-p:r=tap rt=No ta=1;round-iu-p:line=6.67 total=40/2 saved=20;varwriteback-iu-p:r=wbp/21;evaluate-iu-p:r=7/evp/12/3 ok=No;recref-iu-p:open=u1 set=rrp;transfer-iu-p:r=1/v1/10;clearinit-iu-p:clear=0//[] init=1//0;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iu-b:r=tab rt=No ta=1;round-iu-b:line=6.67 total=40/2 saved=20;varwriteback-iu-b:r=wbb/21;evaluate-iu-b:r=7/evb/12/3 ok=No;recref-iu-b:open=u1 set=rrb;transfer-iu-b:r=1/v1/10;clearinit-iu-b:clear=0//[] init=1//0;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iu-a:r=taa rt=No ta=1;round-iu-a:line=6.67 total=40/2 saved=20;varwriteback-iu-a:r=wba/21;evaluate-iu-a:r=7/eva/12/3 ok=No;recref-iu-a:open=u1 set=rra;transfer-iu-a:r=1/v1/10;clearinit-iu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalU_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-iu-p,w-assigntemp-iu-p,w-round-iu-p,w-varwriteback-iu-p,w-evaluate-iu-p,w-recref-iu-p,w-transfer-iu-p,w-clearinit-iu-p,mf,w-assign-iu-b,w-assigntemp-iu-b,w-round-iu-b,w-varwriteback-iu-b,w-evaluate-iu-b,w-recref-iu-b,w-transfer-iu-b,w-clearinit-iu-b,ml,w-assign-iu-a,w-assigntemp-iu-a,w-round-iu-a,w-varwriteback-iu-a,w-evaluate-iu-a,w-recref-iu-a,w-transfer-iu-a,w-clearinit-iu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iu-p:r=tap rt=No ta=1;round-iu-p:line=6.67 total=40/2 saved=20;varwriteback-iu-p:r=wbp/21;evaluate-iu-p:r=7/evp/12/3 ok=No;recref-iu-p:open=u1 set=rrp;transfer-iu-p:r=1/v1/10;clearinit-iu-p:clear=0//[] init=1//0;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iu-b:r=tab rt=No ta=1;round-iu-b:line=6.67 total=40/2 saved=20;varwriteback-iu-b:r=wbb/21;evaluate-iu-b:r=7/evb/12/3 ok=No;recref-iu-b:open=u1 set=rrb;transfer-iu-b:r=1/v1/10;clearinit-iu-b:clear=0//[] init=1//0;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iu-a:r=taa rt=No ta=1;round-iu-a:line=6.67 total=40/2 saved=20;varwriteback-iu-a:r=wba/21;evaluate-iu-a:r=7/eva/12/3 ok=No;recref-iu-a:open=u1 set=rra;transfer-iu-a:r=1/v1/10;clearinit-iu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalU_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-iu-p,w-assigntemp-iu-p,w-round-iu-p,w-varwriteback-iu-p,w-evaluate-iu-p,w-recref-iu-p,w-transfer-iu-p,w-clearinit-iu-p,mf,w-assign-iu-b,w-assigntemp-iu-b,w-round-iu-b,w-varwriteback-iu-b,w-evaluate-iu-b,w-recref-iu-b,w-transfer-iu-b,w-clearinit-iu-b,mf,w-assign-iu-a,w-assigntemp-iu-a,w-round-iu-a,w-varwriteback-iu-a,w-evaluate-iu-a,w-recref-iu-a,w-transfer-iu-a,w-clearinit-iu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iu-p:r=tap rt=No ta=1;round-iu-p:line=6.67 total=40/2 saved=20;varwriteback-iu-p:r=wbp/21;evaluate-iu-p:r=7/evp/12/3 ok=No;recref-iu-p:open=u1 set=rrp;transfer-iu-p:r=1/v1/10;clearinit-iu-p:clear=0//[] init=1//0;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iu-b:r=tab rt=No ta=1;round-iu-b:line=6.67 total=40/2 saved=20;varwriteback-iu-b:r=wbb/21;evaluate-iu-b:r=7/evb/12/3 ok=No;recref-iu-b:open=u1 set=rrb;transfer-iu-b:r=1/v1/10;clearinit-iu-b:clear=0//[] init=1//0;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iu-a:r=taa rt=No ta=1;round-iu-a:line=6.67 total=40/2 saved=20;varwriteback-iu-a:r=wba/21;evaluate-iu-a:r=7/eva/12/3 ok=No;recref-iu-a:open=u1 set=rra;transfer-iu-a:r=1/v1/10;clearinit-iu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalU_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-iu-p,w-assigntemp-iu-p,w-round-iu-p,w-varwriteback-iu-p,w-evaluate-iu-p,w-recref-iu-p,w-transfer-iu-p,w-clearinit-iu-p,mf,w-assign-iu-b,w-assigntemp-iu-b,w-round-iu-b,w-varwriteback-iu-b,w-evaluate-iu-b,w-recref-iu-b,w-transfer-iu-b,w-clearinit-iu-b,ml,w-assign-iu-a,w-assigntemp-iu-a,w-round-iu-a,w-varwriteback-iu-a,w-evaluate-iu-a,w-recref-iu-a,w-transfer-iu-a,w-clearinit-iu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp;assigntemp-iu-p:r=tap rt=No ta=1;round-iu-p:line=6.67 total=40/2 saved=20;varwriteback-iu-p:r=wbp/21;evaluate-iu-p:r=7/evp/12/3 ok=No;recref-iu-p:open=u1 set=rrp;transfer-iu-p:r=1/v1/10;clearinit-iu-p:clear=0//[] init=1//0;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb;assigntemp-iu-b:r=tab rt=No ta=1;round-iu-b:line=6.67 total=40/2 saved=20;varwriteback-iu-b:r=wbb/21;evaluate-iu-b:r=7/evb/12/3 ok=No;recref-iu-b:open=u1 set=rrb;transfer-iu-b:r=1/v1/10;clearinit-iu-b:clear=0//[] init=1//0;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra;assigntemp-iu-a:r=taa rt=No ta=1;round-iu-a:line=6.67 total=40/2 saved=20;varwriteback-iu-a:r=wba/21;evaluate-iu-a:r=7/eva/12/3 ok=No;recref-iu-a:open=u1 set=rra;transfer-iu-a:r=1/v1/10;clearinit-iu-a:clear=0//[] init=1//0;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalU_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-iu-p,x-assigntemp-iu-p,x-round-iu-p,x-varwriteback-iu-p,x-evaluate-iu-p,x-recref-iu-p,x-transfer-iu-p,x-clearinit-iu-p,mf,x-assign-iu-b,x-assigntemp-iu-b,x-round-iu-b,x-varwriteback-iu-b,x-evaluate-iu-b,x-recref-iu-b,x-transfer-iu-b,x-clearinit-iu-b,mf,x-assign-iu-a,x-assigntemp-iu-a,x-round-iu-a,x-varwriteback-iu-a,x-evaluate-iu-a,x-recref-iu-a,x-transfer-iu-a,x-clearinit-iu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=2011/21;assigntemp-iu-p:r=tap rt=No ta=1 db=2021/21;round-iu-p:line=6.67 total=41/2 saved=20 db=2031/42;varwriteback-iu-p:r=wbp/21 db=2041/22;evaluate-iu-p:r=7/evp/12/3 ok=No db=2051/13;recref-iu-p:open=u1 set=rrp db=2061/21;transfer-iu-p:r=1/v1/10 db=2071/11;clearinit-iu-p:clear=0//[] init=1//0 db=2081/1;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=2012/21;assigntemp-iu-b:r=tab rt=No ta=1 db=2022/21;round-iu-b:line=6.67 total=41/2 saved=20 db=2032/42;varwriteback-iu-b:r=wbb/21 db=2042/22;evaluate-iu-b:r=7/evb/12/3 ok=No db=2052/13;recref-iu-b:open=u1 set=rrb db=2062/21;transfer-iu-b:r=1/v1/10 db=2072/11;clearinit-iu-b:clear=0//[] init=1//0 db=2082/1;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=2013/21;assigntemp-iu-a:r=taa rt=No ta=1 db=2023/21;round-iu-a:line=6.67 total=41/2 saved=20 db=2033/42;varwriteback-iu-a:r=wba/21 db=2043/22;evaluate-iu-a:r=7/eva/12/3 ok=No db=2053/13;recref-iu-a:open=u1 set=rra db=2063/21;transfer-iu-a:r=1/v1/10 db=2073/11;clearinit-iu-a:clear=0//[] init=1//0 db=2083/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalU_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-iu-p,x-assigntemp-iu-p,x-round-iu-p,x-varwriteback-iu-p,x-evaluate-iu-p,x-recref-iu-p,x-transfer-iu-p,x-clearinit-iu-p,mf,x-assign-iu-b,x-assigntemp-iu-b,x-round-iu-b,x-varwriteback-iu-b,x-evaluate-iu-b,x-recref-iu-b,x-transfer-iu-b,x-clearinit-iu-b,ml,x-assign-iu-a,x-assigntemp-iu-a,x-round-iu-a,x-varwriteback-iu-a,x-evaluate-iu-a,x-recref-iu-a,x-transfer-iu-a,x-clearinit-iu-a,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=2011/21;assigntemp-iu-p:r=tap rt=No ta=1 db=2021/21;round-iu-p:line=6.67 total=41/2 saved=20 db=2031/42;varwriteback-iu-p:r=wbp/21 db=2041/22;evaluate-iu-p:r=7/evp/12/3 ok=No db=2051/13;recref-iu-p:open=u1 set=rrp db=2061/21;transfer-iu-p:r=1/v1/10 db=2071/11;clearinit-iu-p:clear=0//[] init=1//0 db=2081/1;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=2012/21;assigntemp-iu-b:r=tab rt=No ta=1 db=2022/21;round-iu-b:line=6.67 total=41/2 saved=20 db=2032/42;varwriteback-iu-b:r=wbb/21 db=2042/22;evaluate-iu-b:r=7/evb/12/3 ok=No db=2052/13;recref-iu-b:open=u1 set=rrb db=2062/21;transfer-iu-b:r=1/v1/10 db=2072/11;clearinit-iu-b:clear=0//[] init=1//0 db=2082/1;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=2013/21;assigntemp-iu-a:r=taa rt=No ta=1 db=2023/21;round-iu-a:line=6.67 total=41/2 saved=20 db=2033/42;varwriteback-iu-a:r=wba/21 db=2043/22;evaluate-iu-a:r=7/eva/12/3 ok=No db=2053/13;recref-iu-a:open=u1 set=rra db=2063/21;transfer-iu-a:r=1/v1/10 db=2073/11;clearinit-iu-a:clear=0//[] init=1//0 db=2083/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalU_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-iu-p,x-assigntemp-iu-p,x-round-iu-p,x-varwriteback-iu-p,x-evaluate-iu-p,x-recref-iu-p,x-transfer-iu-p,x-clearinit-iu-p,mf,x-assign-iu-b,x-assigntemp-iu-b,x-round-iu-b,x-varwriteback-iu-b,x-evaluate-iu-b,x-recref-iu-b,x-transfer-iu-b,x-clearinit-iu-b,mf,x-assign-iu-a,x-assigntemp-iu-a,x-round-iu-a,x-varwriteback-iu-a,x-evaluate-iu-a,x-recref-iu-a,x-transfer-iu-a,x-clearinit-iu-a', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=2011/21;assigntemp-iu-p:r=tap rt=No ta=1 db=2021/21;round-iu-p:line=6.67 total=41/2 saved=20 db=2031/42;varwriteback-iu-p:r=wbp/21 db=2041/22;evaluate-iu-p:r=7/evp/12/3 ok=No db=2051/13;recref-iu-p:open=u1 set=rrp db=2061/21;transfer-iu-p:r=1/v1/10 db=2071/11;clearinit-iu-p:clear=0//[] init=1//0 db=2081/1;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=2012/21;assigntemp-iu-b:r=tab rt=No ta=1 db=2022/21;round-iu-b:line=6.67 total=41/2 saved=20 db=2032/42;varwriteback-iu-b:r=wbb/21 db=2042/22;evaluate-iu-b:r=7/evb/12/3 ok=No db=2052/13;recref-iu-b:open=u1 set=rrb db=2062/21;transfer-iu-b:r=1/v1/10 db=2072/11;clearinit-iu-b:clear=0//[] init=1//0 db=2082/1;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=2013/21;assigntemp-iu-a:r=taa rt=No ta=1 db=2023/21;round-iu-a:line=6.67 total=41/2 saved=20 db=2033/42;varwriteback-iu-a:r=wba/21 db=2043/22;evaluate-iu-a:r=7/eva/12/3 ok=No db=2053/13;recref-iu-a:open=u1 set=rra db=2063/21;transfer-iu-a:r=1/v1/10 db=2073/11;clearinit-iu-a:clear=0//[] init=1//0 db=2083/1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_DeepGlobalU_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-iu-p,x-assigntemp-iu-p,x-round-iu-p,x-varwriteback-iu-p,x-evaluate-iu-p,x-recref-iu-p,x-transfer-iu-p,x-clearinit-iu-p,mf,x-assign-iu-b,x-assigntemp-iu-b,x-round-iu-b,x-varwriteback-iu-b,x-evaluate-iu-b,x-recref-iu-b,x-transfer-iu-b,x-clearinit-iu-b,ml,x-assign-iu-a,x-assigntemp-iu-a,x-round-iu-a,x-varwriteback-iu-a,x-evaluate-iu-a,x-recref-iu-a,x-transfer-iu-a,x-clearinit-iu-a', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=25;');
        Observer.Expect('write log', 'assign-iu-p:r=u1 o=asp rm=1 om=0 r2=asp gph=hdrp db=2011/21;assigntemp-iu-p:r=tap rt=No ta=1 db=2021/21;round-iu-p:line=6.67 total=41/2 saved=20 db=2031/42;varwriteback-iu-p:r=wbp/21 db=2041/22;evaluate-iu-p:r=7/evp/12/3 ok=No db=2051/13;recref-iu-p:open=u1 set=rrp db=2061/21;transfer-iu-p:r=1/v1/10 db=2071/11;clearinit-iu-p:clear=0//[] init=1//0 db=2081/1;assign-iu-b:r=u1 o=asb rm=1 om=0 r2=asb gph=hdrb db=2012/21;assigntemp-iu-b:r=tab rt=No ta=1 db=2022/21;round-iu-b:line=6.67 total=41/2 saved=20 db=2032/42;varwriteback-iu-b:r=wbb/21 db=2042/22;evaluate-iu-b:r=7/evb/12/3 ok=No db=2052/13;recref-iu-b:open=u1 set=rrb db=2062/21;transfer-iu-b:r=1/v1/10 db=2072/11;clearinit-iu-b:clear=0//[] init=1//0 db=2082/1;assign-iu-a:r=u1 o=asa rm=1 om=0 r2=asa gph=hdra db=2013/21;assigntemp-iu-a:r=taa rt=No ta=1 db=2023/21;round-iu-a:line=6.67 total=41/2 saved=20 db=2033/42;varwriteback-iu-a:r=wba/21 db=2043/22;evaluate-iu-a:r=7/eva/12/3 ok=No db=2053/13;recref-iu-a:open=u1 set=rra db=2063/21;transfer-iu-a:r=1/v1/10 db=2073/11;clearinit-iu-a:clear=0//[] init=1//0 db=2083/1;');
        Observer.Expect('caller rows', 'after v=1 u=25');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=25 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssign_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tlv-p,w-assign-tlu-p,w-assign-tgv-p,w-assign-tgu-p,w-assign-tm-p,w-assign-gm-p,w-assign-gv-p,w-assign-gu-p,w-assign-iv-p,w-assign-iu-p,mf,w-assign-tlv-b,w-assign-tlu-b,w-assign-tgv-b,w-assign-tgu-b,w-assign-tm-b,w-assign-gm-b,w-assign-gv-b,w-assign-gu-b,w-assign-iv-b,w-assign-iu-b,mf,w-assign-tlv-a,w-assign-tlu-a,w-assign-tgv-a,w-assign-tgu-a,w-assign-tm-a,w-assign-gm-a,w-assign-gv-a,w-assign-gu-a,w-assign-iv-a,w-assign-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssign_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assign-tlv-p,w-assign-tlu-p,w-assign-tgv-p,w-assign-tgu-p,w-assign-tm-p,w-assign-gm-p,w-assign-gv-p,w-assign-gu-p,w-assign-iv-p,w-assign-iu-p,mf,w-assign-tlv-b,w-assign-tlu-b,w-assign-tgv-b,w-assign-tgu-b,w-assign-tm-b,w-assign-gm-b,w-assign-gv-b,w-assign-gu-b,w-assign-iv-b,w-assign-iu-b,ml,w-assign-tlv-a,w-assign-tlu-a,w-assign-tgv-a,w-assign-tgu-a,w-assign-tm-a,w-assign-gm-a,w-assign-gv-a,w-assign-gu-a,w-assign-iv-a,w-assign-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssign_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tlv-p,w-assign-tlu-p,w-assign-tgv-p,w-assign-tgu-p,w-assign-tm-p,w-assign-gm-p,w-assign-gv-p,w-assign-gu-p,w-assign-iv-p,w-assign-iu-p,mf,w-assign-tlv-b,w-assign-tlu-b,w-assign-tgv-b,w-assign-tgu-b,w-assign-tm-b,w-assign-gm-b,w-assign-gv-b,w-assign-gu-b,w-assign-iv-b,w-assign-iu-b,mf,w-assign-tlv-a,w-assign-tlu-a,w-assign-tgv-a,w-assign-tgu-a,w-assign-tm-a,w-assign-gm-a,w-assign-gv-a,w-assign-gu-a,w-assign-iv-a,w-assign-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssign_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assign-tlv-p,w-assign-tlu-p,w-assign-tgv-p,w-assign-tgu-p,w-assign-tm-p,w-assign-gm-p,w-assign-gv-p,w-assign-gu-p,w-assign-iv-p,w-assign-iu-p,mf,w-assign-tlv-b,w-assign-tlu-b,w-assign-tgv-b,w-assign-tgu-b,w-assign-tm-b,w-assign-gm-b,w-assign-gv-b,w-assign-gu-b,w-assign-iv-b,w-assign-iu-b,ml,w-assign-tlv-a,w-assign-tlu-a,w-assign-tgv-a,w-assign-tgu-a,w-assign-tm-a,w-assign-gm-a,w-assign-gv-a,w-assign-gu-a,w-assign-iv-a,w-assign-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssign_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tlv-p,x-assign-tlu-p,x-assign-tgv-p,x-assign-tgu-p,x-assign-tm-p,x-assign-gm-p,x-assign-gv-p,x-assign-gu-p,x-assign-iv-p,x-assign-iu-p,mf,x-assign-tlv-b,x-assign-tlu-b,x-assign-tgv-b,x-assign-tgu-b,x-assign-tm-b,x-assign-gm-b,x-assign-gv-b,x-assign-gu-b,x-assign-iv-b,x-assign-iu-b,mf,x-assign-tlv-a,x-assign-tlu-a,x-assign-tgv-a,x-assign-tgu-a,x-assign-tm-a,x-assign-gm-a,x-assign-gv-a,x-assign-gu-a,x-assign-iv-a,x-assign-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssign_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assign-tlv-p,x-assign-tlu-p,x-assign-tgv-p,x-assign-tgu-p,x-assign-tm-p,x-assign-gm-p,x-assign-gv-p,x-assign-gu-p,x-assign-iv-p,x-assign-iu-p,mf,x-assign-tlv-b,x-assign-tlu-b,x-assign-tgv-b,x-assign-tgu-b,x-assign-tm-b,x-assign-gm-b,x-assign-gv-b,x-assign-gu-b,x-assign-iv-b,x-assign-iu-b,ml,x-assign-tlv-a,x-assign-tlu-a,x-assign-tgv-a,x-assign-tgu-a,x-assign-tm-a,x-assign-gm-a,x-assign-gv-a,x-assign-gu-a,x-assign-iv-a,x-assign-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssign_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tlv-p,x-assign-tlu-p,x-assign-tgv-p,x-assign-tgu-p,x-assign-tm-p,x-assign-gm-p,x-assign-gv-p,x-assign-gu-p,x-assign-iv-p,x-assign-iu-p,mf,x-assign-tlv-b,x-assign-tlu-b,x-assign-tgv-b,x-assign-tgu-b,x-assign-tm-b,x-assign-gm-b,x-assign-gv-b,x-assign-gu-b,x-assign-iv-b,x-assign-iu-b,mf,x-assign-tlv-a,x-assign-tlu-a,x-assign-tgv-a,x-assign-tgu-a,x-assign-tm-a,x-assign-gm-a,x-assign-gv-a,x-assign-gu-a,x-assign-iv-a,x-assign-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssign_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assign-tlv-p,x-assign-tlu-p,x-assign-tgv-p,x-assign-tgu-p,x-assign-tm-p,x-assign-gm-p,x-assign-gv-p,x-assign-gu-p,x-assign-iv-p,x-assign-iu-p,mf,x-assign-tlv-b,x-assign-tlu-b,x-assign-tgv-b,x-assign-tgu-b,x-assign-tm-b,x-assign-gm-b,x-assign-gv-b,x-assign-gu-b,x-assign-iv-b,x-assign-iu-b,ml,x-assign-tlv-a,x-assign-tlu-a,x-assign-tgv-a,x-assign-tgu-a,x-assign-tm-a,x-assign-gm-a,x-assign-gv-a,x-assign-gu-a,x-assign-iv-a,x-assign-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssignTemp_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assigntemp-tlv-p,w-assigntemp-tlu-p,w-assigntemp-tgv-p,w-assigntemp-tgu-p,w-assigntemp-tm-p,w-assigntemp-gm-p,w-assigntemp-gv-p,w-assigntemp-gu-p,w-assigntemp-iv-p,w-assigntemp-iu-p,mf,w-assigntemp-tlv-b,w-assigntemp-tlu-b,w-assigntemp-tgv-b,w-assigntemp-tgu-b,w-assigntemp-tm-b,w-assigntemp-gm-b,w-assigntemp-gv-b,w-assigntemp-gu-b,w-assigntemp-iv-b,w-assigntemp-iu-b,mf,w-assigntemp-tlv-a,w-assigntemp-tlu-a,w-assigntemp-tgv-a,w-assigntemp-tgu-a,w-assigntemp-tm-a,w-assigntemp-gm-a,w-assigntemp-gv-a,w-assigntemp-gu-a,w-assigntemp-iv-a,w-assigntemp-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssignTemp_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-assigntemp-tlv-p,w-assigntemp-tlu-p,w-assigntemp-tgv-p,w-assigntemp-tgu-p,w-assigntemp-tm-p,w-assigntemp-gm-p,w-assigntemp-gv-p,w-assigntemp-gu-p,w-assigntemp-iv-p,w-assigntemp-iu-p,mf,w-assigntemp-tlv-b,w-assigntemp-tlu-b,w-assigntemp-tgv-b,w-assigntemp-tgu-b,w-assigntemp-tm-b,w-assigntemp-gm-b,w-assigntemp-gv-b,w-assigntemp-gu-b,w-assigntemp-iv-b,w-assigntemp-iu-b,ml,w-assigntemp-tlv-a,w-assigntemp-tlu-a,w-assigntemp-tgv-a,w-assigntemp-tgu-a,w-assigntemp-tm-a,w-assigntemp-gm-a,w-assigntemp-gv-a,w-assigntemp-gu-a,w-assigntemp-iv-a,w-assigntemp-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssignTemp_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assigntemp-tlv-p,w-assigntemp-tlu-p,w-assigntemp-tgv-p,w-assigntemp-tgu-p,w-assigntemp-tm-p,w-assigntemp-gm-p,w-assigntemp-gv-p,w-assigntemp-gu-p,w-assigntemp-iv-p,w-assigntemp-iu-p,mf,w-assigntemp-tlv-b,w-assigntemp-tlu-b,w-assigntemp-tgv-b,w-assigntemp-tgu-b,w-assigntemp-tm-b,w-assigntemp-gm-b,w-assigntemp-gv-b,w-assigntemp-gu-b,w-assigntemp-iv-b,w-assigntemp-iu-b,mf,w-assigntemp-tlv-a,w-assigntemp-tlu-a,w-assigntemp-tgv-a,w-assigntemp-tgu-a,w-assigntemp-tm-a,w-assigntemp-gm-a,w-assigntemp-gv-a,w-assigntemp-gu-a,w-assigntemp-iv-a,w-assigntemp-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssignTemp_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-assigntemp-tlv-p,w-assigntemp-tlu-p,w-assigntemp-tgv-p,w-assigntemp-tgu-p,w-assigntemp-tm-p,w-assigntemp-gm-p,w-assigntemp-gv-p,w-assigntemp-gu-p,w-assigntemp-iv-p,w-assigntemp-iu-p,mf,w-assigntemp-tlv-b,w-assigntemp-tlu-b,w-assigntemp-tgv-b,w-assigntemp-tgu-b,w-assigntemp-tm-b,w-assigntemp-gm-b,w-assigntemp-gv-b,w-assigntemp-gu-b,w-assigntemp-iv-b,w-assigntemp-iu-b,ml,w-assigntemp-tlv-a,w-assigntemp-tlu-a,w-assigntemp-tgv-a,w-assigntemp-tgu-a,w-assigntemp-tm-a,w-assigntemp-gm-a,w-assigntemp-gv-a,w-assigntemp-gu-a,w-assigntemp-iv-a,w-assigntemp-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssignTemp_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assigntemp-tlv-p,x-assigntemp-tlu-p,x-assigntemp-tgv-p,x-assigntemp-tgu-p,x-assigntemp-tm-p,x-assigntemp-gm-p,x-assigntemp-gv-p,x-assigntemp-gu-p,x-assigntemp-iv-p,x-assigntemp-iu-p,mf,x-assigntemp-tlv-b,x-assigntemp-tlu-b,x-assigntemp-tgv-b,x-assigntemp-tgu-b,x-assigntemp-tm-b,x-assigntemp-gm-b,x-assigntemp-gv-b,x-assigntemp-gu-b,x-assigntemp-iv-b,x-assigntemp-iu-b,mf,x-assigntemp-tlv-a,x-assigntemp-tlu-a,x-assigntemp-tgv-a,x-assigntemp-tgu-a,x-assigntemp-tm-a,x-assigntemp-gm-a,x-assigntemp-gv-a,x-assigntemp-gu-a,x-assigntemp-iv-a,x-assigntemp-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssignTemp_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-assigntemp-tlv-p,x-assigntemp-tlu-p,x-assigntemp-tgv-p,x-assigntemp-tgu-p,x-assigntemp-tm-p,x-assigntemp-gm-p,x-assigntemp-gv-p,x-assigntemp-gu-p,x-assigntemp-iv-p,x-assigntemp-iu-p,mf,x-assigntemp-tlv-b,x-assigntemp-tlu-b,x-assigntemp-tgv-b,x-assigntemp-tgu-b,x-assigntemp-tm-b,x-assigntemp-gm-b,x-assigntemp-gv-b,x-assigntemp-gu-b,x-assigntemp-iv-b,x-assigntemp-iu-b,ml,x-assigntemp-tlv-a,x-assigntemp-tlu-a,x-assigntemp-tgv-a,x-assigntemp-tgu-a,x-assigntemp-tm-a,x-assigntemp-gm-a,x-assigntemp-gv-a,x-assigntemp-gu-a,x-assigntemp-iv-a,x-assigntemp-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssignTemp_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assigntemp-tlv-p,x-assigntemp-tlu-p,x-assigntemp-tgv-p,x-assigntemp-tgu-p,x-assigntemp-tm-p,x-assigntemp-gm-p,x-assigntemp-gv-p,x-assigntemp-gu-p,x-assigntemp-iv-p,x-assigntemp-iu-p,mf,x-assigntemp-tlv-b,x-assigntemp-tlu-b,x-assigntemp-tgv-b,x-assigntemp-tgu-b,x-assigntemp-tm-b,x-assigntemp-gm-b,x-assigntemp-gv-b,x-assigntemp-gu-b,x-assigntemp-iv-b,x-assigntemp-iu-b,mf,x-assigntemp-tlv-a,x-assigntemp-tlu-a,x-assigntemp-tgv-a,x-assigntemp-tgu-a,x-assigntemp-tm-a,x-assigntemp-gm-a,x-assigntemp-gv-a,x-assigntemp-gu-a,x-assigntemp-iv-a,x-assigntemp-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindAssignTemp_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-assigntemp-tlv-p,x-assigntemp-tlu-p,x-assigntemp-tgv-p,x-assigntemp-tgu-p,x-assigntemp-tm-p,x-assigntemp-gm-p,x-assigntemp-gv-p,x-assigntemp-gu-p,x-assigntemp-iv-p,x-assigntemp-iu-p,mf,x-assigntemp-tlv-b,x-assigntemp-tlu-b,x-assigntemp-tgv-b,x-assigntemp-tgu-b,x-assigntemp-tm-b,x-assigntemp-gm-b,x-assigntemp-gv-b,x-assigntemp-gu-b,x-assigntemp-iv-b,x-assigntemp-iu-b,ml,x-assigntemp-tlv-a,x-assigntemp-tlu-a,x-assigntemp-tgv-a,x-assigntemp-tgu-a,x-assigntemp-tm-a,x-assigntemp-gm-a,x-assigntemp-gv-a,x-assigntemp-gu-a,x-assigntemp-iv-a,x-assigntemp-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRound_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-round-tlv-p,w-round-tlu-p,w-round-tgv-p,w-round-tgu-p,w-round-tm-p,w-round-gm-p,w-round-gv-p,w-round-gu-p,w-round-iv-p,w-round-iu-p,mf,w-round-tlv-b,w-round-tlu-b,w-round-tgv-b,w-round-tgu-b,w-round-tm-b,w-round-gm-b,w-round-gv-b,w-round-gu-b,w-round-iv-b,w-round-iu-b,mf,w-round-tlv-a,w-round-tlu-a,w-round-tgv-a,w-round-tgu-a,w-round-tm-a,w-round-gm-a,w-round-gv-a,w-round-gu-a,w-round-iv-a,w-round-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRound_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-round-tlv-p,w-round-tlu-p,w-round-tgv-p,w-round-tgu-p,w-round-tm-p,w-round-gm-p,w-round-gv-p,w-round-gu-p,w-round-iv-p,w-round-iu-p,mf,w-round-tlv-b,w-round-tlu-b,w-round-tgv-b,w-round-tgu-b,w-round-tm-b,w-round-gm-b,w-round-gv-b,w-round-gu-b,w-round-iv-b,w-round-iu-b,ml,w-round-tlv-a,w-round-tlu-a,w-round-tgv-a,w-round-tgu-a,w-round-tm-a,w-round-gm-a,w-round-gv-a,w-round-gu-a,w-round-iv-a,w-round-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRound_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-round-tlv-p,w-round-tlu-p,w-round-tgv-p,w-round-tgu-p,w-round-tm-p,w-round-gm-p,w-round-gv-p,w-round-gu-p,w-round-iv-p,w-round-iu-p,mf,w-round-tlv-b,w-round-tlu-b,w-round-tgv-b,w-round-tgu-b,w-round-tm-b,w-round-gm-b,w-round-gv-b,w-round-gu-b,w-round-iv-b,w-round-iu-b,mf,w-round-tlv-a,w-round-tlu-a,w-round-tgv-a,w-round-tgu-a,w-round-tm-a,w-round-gm-a,w-round-gv-a,w-round-gu-a,w-round-iv-a,w-round-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRound_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-round-tlv-p,w-round-tlu-p,w-round-tgv-p,w-round-tgu-p,w-round-tm-p,w-round-gm-p,w-round-gv-p,w-round-gu-p,w-round-iv-p,w-round-iu-p,mf,w-round-tlv-b,w-round-tlu-b,w-round-tgv-b,w-round-tgu-b,w-round-tm-b,w-round-gm-b,w-round-gv-b,w-round-gu-b,w-round-iv-b,w-round-iu-b,ml,w-round-tlv-a,w-round-tlu-a,w-round-tgv-a,w-round-tgu-a,w-round-tm-a,w-round-gm-a,w-round-gv-a,w-round-gu-a,w-round-iv-a,w-round-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRound_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-round-tlv-p,x-round-tlu-p,x-round-tgv-p,x-round-tgu-p,x-round-tm-p,x-round-gm-p,x-round-gv-p,x-round-gu-p,x-round-iv-p,x-round-iu-p,mf,x-round-tlv-b,x-round-tlu-b,x-round-tgv-b,x-round-tgu-b,x-round-tm-b,x-round-gm-b,x-round-gv-b,x-round-gu-b,x-round-iv-b,x-round-iu-b,mf,x-round-tlv-a,x-round-tlu-a,x-round-tgv-a,x-round-tgu-a,x-round-tm-a,x-round-gm-a,x-round-gv-a,x-round-gu-a,x-round-iv-a,x-round-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRound_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-round-tlv-p,x-round-tlu-p,x-round-tgv-p,x-round-tgu-p,x-round-tm-p,x-round-gm-p,x-round-gv-p,x-round-gu-p,x-round-iv-p,x-round-iu-p,mf,x-round-tlv-b,x-round-tlu-b,x-round-tgv-b,x-round-tgu-b,x-round-tm-b,x-round-gm-b,x-round-gv-b,x-round-gu-b,x-round-iv-b,x-round-iu-b,ml,x-round-tlv-a,x-round-tlu-a,x-round-tgv-a,x-round-tgu-a,x-round-tm-a,x-round-gm-a,x-round-gv-a,x-round-gu-a,x-round-iv-a,x-round-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRound_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-round-tlv-p,x-round-tlu-p,x-round-tgv-p,x-round-tgu-p,x-round-tm-p,x-round-gm-p,x-round-gv-p,x-round-gu-p,x-round-iv-p,x-round-iu-p,mf,x-round-tlv-b,x-round-tlu-b,x-round-tgv-b,x-round-tgu-b,x-round-tm-b,x-round-gm-b,x-round-gv-b,x-round-gu-b,x-round-iv-b,x-round-iu-b,mf,x-round-tlv-a,x-round-tlu-a,x-round-tgv-a,x-round-tgu-a,x-round-tm-a,x-round-gm-a,x-round-gv-a,x-round-gu-a,x-round-iv-a,x-round-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRound_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-round-tlv-p,x-round-tlu-p,x-round-tgv-p,x-round-tgu-p,x-round-tm-p,x-round-gm-p,x-round-gv-p,x-round-gu-p,x-round-iv-p,x-round-iu-p,mf,x-round-tlv-b,x-round-tlu-b,x-round-tgv-b,x-round-tgu-b,x-round-tm-b,x-round-gm-b,x-round-gv-b,x-round-gu-b,x-round-iv-b,x-round-iu-b,ml,x-round-tlv-a,x-round-tlu-a,x-round-tgv-a,x-round-tgu-a,x-round-tm-a,x-round-gm-a,x-round-gv-a,x-round-gu-a,x-round-iv-a,x-round-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindVarWriteBack_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-varwriteback-tlv-p,w-varwriteback-tlu-p,w-varwriteback-tgv-p,w-varwriteback-tgu-p,w-varwriteback-tm-p,w-varwriteback-gm-p,w-varwriteback-gv-p,w-varwriteback-gu-p,w-varwriteback-iv-p,w-varwriteback-iu-p,mf,w-varwriteback-tlv-b,w-varwriteback-tlu-b,w-varwriteback-tgv-b,w-varwriteback-tgu-b,w-varwriteback-tm-b,w-varwriteback-gm-b,w-varwriteback-gv-b,w-varwriteback-gu-b,w-varwriteback-iv-b,w-varwriteback-iu-b,mf,w-varwriteback-tlv-a,w-varwriteback-tlu-a,w-varwriteback-tgv-a,w-varwriteback-tgu-a,w-varwriteback-tm-a,w-varwriteback-gm-a,w-varwriteback-gv-a,w-varwriteback-gu-a,w-varwriteback-iv-a,w-varwriteback-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindVarWriteBack_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-varwriteback-tlv-p,w-varwriteback-tlu-p,w-varwriteback-tgv-p,w-varwriteback-tgu-p,w-varwriteback-tm-p,w-varwriteback-gm-p,w-varwriteback-gv-p,w-varwriteback-gu-p,w-varwriteback-iv-p,w-varwriteback-iu-p,mf,w-varwriteback-tlv-b,w-varwriteback-tlu-b,w-varwriteback-tgv-b,w-varwriteback-tgu-b,w-varwriteback-tm-b,w-varwriteback-gm-b,w-varwriteback-gv-b,w-varwriteback-gu-b,w-varwriteback-iv-b,w-varwriteback-iu-b,ml,w-varwriteback-tlv-a,w-varwriteback-tlu-a,w-varwriteback-tgv-a,w-varwriteback-tgu-a,w-varwriteback-tm-a,w-varwriteback-gm-a,w-varwriteback-gv-a,w-varwriteback-gu-a,w-varwriteback-iv-a,w-varwriteback-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindVarWriteBack_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-varwriteback-tlv-p,w-varwriteback-tlu-p,w-varwriteback-tgv-p,w-varwriteback-tgu-p,w-varwriteback-tm-p,w-varwriteback-gm-p,w-varwriteback-gv-p,w-varwriteback-gu-p,w-varwriteback-iv-p,w-varwriteback-iu-p,mf,w-varwriteback-tlv-b,w-varwriteback-tlu-b,w-varwriteback-tgv-b,w-varwriteback-tgu-b,w-varwriteback-tm-b,w-varwriteback-gm-b,w-varwriteback-gv-b,w-varwriteback-gu-b,w-varwriteback-iv-b,w-varwriteback-iu-b,mf,w-varwriteback-tlv-a,w-varwriteback-tlu-a,w-varwriteback-tgv-a,w-varwriteback-tgu-a,w-varwriteback-tm-a,w-varwriteback-gm-a,w-varwriteback-gv-a,w-varwriteback-gu-a,w-varwriteback-iv-a,w-varwriteback-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindVarWriteBack_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-varwriteback-tlv-p,w-varwriteback-tlu-p,w-varwriteback-tgv-p,w-varwriteback-tgu-p,w-varwriteback-tm-p,w-varwriteback-gm-p,w-varwriteback-gv-p,w-varwriteback-gu-p,w-varwriteback-iv-p,w-varwriteback-iu-p,mf,w-varwriteback-tlv-b,w-varwriteback-tlu-b,w-varwriteback-tgv-b,w-varwriteback-tgu-b,w-varwriteback-tm-b,w-varwriteback-gm-b,w-varwriteback-gv-b,w-varwriteback-gu-b,w-varwriteback-iv-b,w-varwriteback-iu-b,ml,w-varwriteback-tlv-a,w-varwriteback-tlu-a,w-varwriteback-tgv-a,w-varwriteback-tgu-a,w-varwriteback-tm-a,w-varwriteback-gm-a,w-varwriteback-gv-a,w-varwriteback-gu-a,w-varwriteback-iv-a,w-varwriteback-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindVarWriteBack_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-varwriteback-tlv-p,x-varwriteback-tlu-p,x-varwriteback-tgv-p,x-varwriteback-tgu-p,x-varwriteback-tm-p,x-varwriteback-gm-p,x-varwriteback-gv-p,x-varwriteback-gu-p,x-varwriteback-iv-p,x-varwriteback-iu-p,mf,x-varwriteback-tlv-b,x-varwriteback-tlu-b,x-varwriteback-tgv-b,x-varwriteback-tgu-b,x-varwriteback-tm-b,x-varwriteback-gm-b,x-varwriteback-gv-b,x-varwriteback-gu-b,x-varwriteback-iv-b,x-varwriteback-iu-b,mf,x-varwriteback-tlv-a,x-varwriteback-tlu-a,x-varwriteback-tgv-a,x-varwriteback-tgu-a,x-varwriteback-tm-a,x-varwriteback-gm-a,x-varwriteback-gv-a,x-varwriteback-gu-a,x-varwriteback-iv-a,x-varwriteback-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindVarWriteBack_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-varwriteback-tlv-p,x-varwriteback-tlu-p,x-varwriteback-tgv-p,x-varwriteback-tgu-p,x-varwriteback-tm-p,x-varwriteback-gm-p,x-varwriteback-gv-p,x-varwriteback-gu-p,x-varwriteback-iv-p,x-varwriteback-iu-p,mf,x-varwriteback-tlv-b,x-varwriteback-tlu-b,x-varwriteback-tgv-b,x-varwriteback-tgu-b,x-varwriteback-tm-b,x-varwriteback-gm-b,x-varwriteback-gv-b,x-varwriteback-gu-b,x-varwriteback-iv-b,x-varwriteback-iu-b,ml,x-varwriteback-tlv-a,x-varwriteback-tlu-a,x-varwriteback-tgv-a,x-varwriteback-tgu-a,x-varwriteback-tm-a,x-varwriteback-gm-a,x-varwriteback-gv-a,x-varwriteback-gu-a,x-varwriteback-iv-a,x-varwriteback-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindVarWriteBack_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-varwriteback-tlv-p,x-varwriteback-tlu-p,x-varwriteback-tgv-p,x-varwriteback-tgu-p,x-varwriteback-tm-p,x-varwriteback-gm-p,x-varwriteback-gv-p,x-varwriteback-gu-p,x-varwriteback-iv-p,x-varwriteback-iu-p,mf,x-varwriteback-tlv-b,x-varwriteback-tlu-b,x-varwriteback-tgv-b,x-varwriteback-tgu-b,x-varwriteback-tm-b,x-varwriteback-gm-b,x-varwriteback-gv-b,x-varwriteback-gu-b,x-varwriteback-iv-b,x-varwriteback-iu-b,mf,x-varwriteback-tlv-a,x-varwriteback-tlu-a,x-varwriteback-tgv-a,x-varwriteback-tgu-a,x-varwriteback-tm-a,x-varwriteback-gm-a,x-varwriteback-gv-a,x-varwriteback-gu-a,x-varwriteback-iv-a,x-varwriteback-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindVarWriteBack_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-varwriteback-tlv-p,x-varwriteback-tlu-p,x-varwriteback-tgv-p,x-varwriteback-tgu-p,x-varwriteback-tm-p,x-varwriteback-gm-p,x-varwriteback-gv-p,x-varwriteback-gu-p,x-varwriteback-iv-p,x-varwriteback-iu-p,mf,x-varwriteback-tlv-b,x-varwriteback-tlu-b,x-varwriteback-tgv-b,x-varwriteback-tgu-b,x-varwriteback-tm-b,x-varwriteback-gm-b,x-varwriteback-gv-b,x-varwriteback-gu-b,x-varwriteback-iv-b,x-varwriteback-iu-b,ml,x-varwriteback-tlv-a,x-varwriteback-tlu-a,x-varwriteback-tgv-a,x-varwriteback-tgu-a,x-varwriteback-tm-a,x-varwriteback-gm-a,x-varwriteback-gv-a,x-varwriteback-gu-a,x-varwriteback-iv-a,x-varwriteback-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindEvaluate_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-evaluate-tlv-p,w-evaluate-tlu-p,w-evaluate-tgv-p,w-evaluate-tgu-p,w-evaluate-tm-p,w-evaluate-gm-p,w-evaluate-gv-p,w-evaluate-gu-p,w-evaluate-iv-p,w-evaluate-iu-p,mf,w-evaluate-tlv-b,w-evaluate-tlu-b,w-evaluate-tgv-b,w-evaluate-tgu-b,w-evaluate-tm-b,w-evaluate-gm-b,w-evaluate-gv-b,w-evaluate-gu-b,w-evaluate-iv-b,w-evaluate-iu-b,mf,w-evaluate-tlv-a,w-evaluate-tlu-a,w-evaluate-tgv-a,w-evaluate-tgu-a,w-evaluate-tm-a,w-evaluate-gm-a,w-evaluate-gv-a,w-evaluate-gu-a,w-evaluate-iv-a,w-evaluate-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindEvaluate_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-evaluate-tlv-p,w-evaluate-tlu-p,w-evaluate-tgv-p,w-evaluate-tgu-p,w-evaluate-tm-p,w-evaluate-gm-p,w-evaluate-gv-p,w-evaluate-gu-p,w-evaluate-iv-p,w-evaluate-iu-p,mf,w-evaluate-tlv-b,w-evaluate-tlu-b,w-evaluate-tgv-b,w-evaluate-tgu-b,w-evaluate-tm-b,w-evaluate-gm-b,w-evaluate-gv-b,w-evaluate-gu-b,w-evaluate-iv-b,w-evaluate-iu-b,ml,w-evaluate-tlv-a,w-evaluate-tlu-a,w-evaluate-tgv-a,w-evaluate-tgu-a,w-evaluate-tm-a,w-evaluate-gm-a,w-evaluate-gv-a,w-evaluate-gu-a,w-evaluate-iv-a,w-evaluate-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindEvaluate_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-evaluate-tlv-p,w-evaluate-tlu-p,w-evaluate-tgv-p,w-evaluate-tgu-p,w-evaluate-tm-p,w-evaluate-gm-p,w-evaluate-gv-p,w-evaluate-gu-p,w-evaluate-iv-p,w-evaluate-iu-p,mf,w-evaluate-tlv-b,w-evaluate-tlu-b,w-evaluate-tgv-b,w-evaluate-tgu-b,w-evaluate-tm-b,w-evaluate-gm-b,w-evaluate-gv-b,w-evaluate-gu-b,w-evaluate-iv-b,w-evaluate-iu-b,mf,w-evaluate-tlv-a,w-evaluate-tlu-a,w-evaluate-tgv-a,w-evaluate-tgu-a,w-evaluate-tm-a,w-evaluate-gm-a,w-evaluate-gv-a,w-evaluate-gu-a,w-evaluate-iv-a,w-evaluate-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindEvaluate_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-evaluate-tlv-p,w-evaluate-tlu-p,w-evaluate-tgv-p,w-evaluate-tgu-p,w-evaluate-tm-p,w-evaluate-gm-p,w-evaluate-gv-p,w-evaluate-gu-p,w-evaluate-iv-p,w-evaluate-iu-p,mf,w-evaluate-tlv-b,w-evaluate-tlu-b,w-evaluate-tgv-b,w-evaluate-tgu-b,w-evaluate-tm-b,w-evaluate-gm-b,w-evaluate-gv-b,w-evaluate-gu-b,w-evaluate-iv-b,w-evaluate-iu-b,ml,w-evaluate-tlv-a,w-evaluate-tlu-a,w-evaluate-tgv-a,w-evaluate-tgu-a,w-evaluate-tm-a,w-evaluate-gm-a,w-evaluate-gv-a,w-evaluate-gu-a,w-evaluate-iv-a,w-evaluate-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindEvaluate_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-evaluate-tlv-p,x-evaluate-tlu-p,x-evaluate-tgv-p,x-evaluate-tgu-p,x-evaluate-tm-p,x-evaluate-gm-p,x-evaluate-gv-p,x-evaluate-gu-p,x-evaluate-iv-p,x-evaluate-iu-p,mf,x-evaluate-tlv-b,x-evaluate-tlu-b,x-evaluate-tgv-b,x-evaluate-tgu-b,x-evaluate-tm-b,x-evaluate-gm-b,x-evaluate-gv-b,x-evaluate-gu-b,x-evaluate-iv-b,x-evaluate-iu-b,mf,x-evaluate-tlv-a,x-evaluate-tlu-a,x-evaluate-tgv-a,x-evaluate-tgu-a,x-evaluate-tm-a,x-evaluate-gm-a,x-evaluate-gv-a,x-evaluate-gu-a,x-evaluate-iv-a,x-evaluate-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindEvaluate_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-evaluate-tlv-p,x-evaluate-tlu-p,x-evaluate-tgv-p,x-evaluate-tgu-p,x-evaluate-tm-p,x-evaluate-gm-p,x-evaluate-gv-p,x-evaluate-gu-p,x-evaluate-iv-p,x-evaluate-iu-p,mf,x-evaluate-tlv-b,x-evaluate-tlu-b,x-evaluate-tgv-b,x-evaluate-tgu-b,x-evaluate-tm-b,x-evaluate-gm-b,x-evaluate-gv-b,x-evaluate-gu-b,x-evaluate-iv-b,x-evaluate-iu-b,ml,x-evaluate-tlv-a,x-evaluate-tlu-a,x-evaluate-tgv-a,x-evaluate-tgu-a,x-evaluate-tm-a,x-evaluate-gm-a,x-evaluate-gv-a,x-evaluate-gu-a,x-evaluate-iv-a,x-evaluate-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindEvaluate_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-evaluate-tlv-p,x-evaluate-tlu-p,x-evaluate-tgv-p,x-evaluate-tgu-p,x-evaluate-tm-p,x-evaluate-gm-p,x-evaluate-gv-p,x-evaluate-gu-p,x-evaluate-iv-p,x-evaluate-iu-p,mf,x-evaluate-tlv-b,x-evaluate-tlu-b,x-evaluate-tgv-b,x-evaluate-tgu-b,x-evaluate-tm-b,x-evaluate-gm-b,x-evaluate-gv-b,x-evaluate-gu-b,x-evaluate-iv-b,x-evaluate-iu-b,mf,x-evaluate-tlv-a,x-evaluate-tlu-a,x-evaluate-tgv-a,x-evaluate-tgu-a,x-evaluate-tm-a,x-evaluate-gm-a,x-evaluate-gv-a,x-evaluate-gu-a,x-evaluate-iv-a,x-evaluate-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindEvaluate_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-evaluate-tlv-p,x-evaluate-tlu-p,x-evaluate-tgv-p,x-evaluate-tgu-p,x-evaluate-tm-p,x-evaluate-gm-p,x-evaluate-gv-p,x-evaluate-gu-p,x-evaluate-iv-p,x-evaluate-iu-p,mf,x-evaluate-tlv-b,x-evaluate-tlu-b,x-evaluate-tgv-b,x-evaluate-tgu-b,x-evaluate-tm-b,x-evaluate-gm-b,x-evaluate-gv-b,x-evaluate-gu-b,x-evaluate-iv-b,x-evaluate-iu-b,ml,x-evaluate-tlv-a,x-evaluate-tlu-a,x-evaluate-tgv-a,x-evaluate-tgu-a,x-evaluate-tm-a,x-evaluate-gm-a,x-evaluate-gv-a,x-evaluate-gu-a,x-evaluate-iv-a,x-evaluate-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRecRef_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-recref-tlv-p,w-recref-tlu-p,w-recref-tgv-p,w-recref-tgu-p,w-recref-tm-p,w-recref-gm-p,w-recref-gv-p,w-recref-gu-p,w-recref-iv-p,w-recref-iu-p,mf,w-recref-tlv-b,w-recref-tlu-b,w-recref-tgv-b,w-recref-tgu-b,w-recref-tm-b,w-recref-gm-b,w-recref-gv-b,w-recref-gu-b,w-recref-iv-b,w-recref-iu-b,mf,w-recref-tlv-a,w-recref-tlu-a,w-recref-tgv-a,w-recref-tgu-a,w-recref-tm-a,w-recref-gm-a,w-recref-gv-a,w-recref-gu-a,w-recref-iv-a,w-recref-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRecRef_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-recref-tlv-p,w-recref-tlu-p,w-recref-tgv-p,w-recref-tgu-p,w-recref-tm-p,w-recref-gm-p,w-recref-gv-p,w-recref-gu-p,w-recref-iv-p,w-recref-iu-p,mf,w-recref-tlv-b,w-recref-tlu-b,w-recref-tgv-b,w-recref-tgu-b,w-recref-tm-b,w-recref-gm-b,w-recref-gv-b,w-recref-gu-b,w-recref-iv-b,w-recref-iu-b,ml,w-recref-tlv-a,w-recref-tlu-a,w-recref-tgv-a,w-recref-tgu-a,w-recref-tm-a,w-recref-gm-a,w-recref-gv-a,w-recref-gu-a,w-recref-iv-a,w-recref-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRecRef_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-recref-tlv-p,w-recref-tlu-p,w-recref-tgv-p,w-recref-tgu-p,w-recref-tm-p,w-recref-gm-p,w-recref-gv-p,w-recref-gu-p,w-recref-iv-p,w-recref-iu-p,mf,w-recref-tlv-b,w-recref-tlu-b,w-recref-tgv-b,w-recref-tgu-b,w-recref-tm-b,w-recref-gm-b,w-recref-gv-b,w-recref-gu-b,w-recref-iv-b,w-recref-iu-b,mf,w-recref-tlv-a,w-recref-tlu-a,w-recref-tgv-a,w-recref-tgu-a,w-recref-tm-a,w-recref-gm-a,w-recref-gv-a,w-recref-gu-a,w-recref-iv-a,w-recref-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRecRef_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-recref-tlv-p,w-recref-tlu-p,w-recref-tgv-p,w-recref-tgu-p,w-recref-tm-p,w-recref-gm-p,w-recref-gv-p,w-recref-gu-p,w-recref-iv-p,w-recref-iu-p,mf,w-recref-tlv-b,w-recref-tlu-b,w-recref-tgv-b,w-recref-tgu-b,w-recref-tm-b,w-recref-gm-b,w-recref-gv-b,w-recref-gu-b,w-recref-iv-b,w-recref-iu-b,ml,w-recref-tlv-a,w-recref-tlu-a,w-recref-tgv-a,w-recref-tgu-a,w-recref-tm-a,w-recref-gm-a,w-recref-gv-a,w-recref-gu-a,w-recref-iv-a,w-recref-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRecRef_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-recref-tlv-p,x-recref-tlu-p,x-recref-tgv-p,x-recref-tgu-p,x-recref-tm-p,x-recref-gm-p,x-recref-gv-p,x-recref-gu-p,x-recref-iv-p,x-recref-iu-p,mf,x-recref-tlv-b,x-recref-tlu-b,x-recref-tgv-b,x-recref-tgu-b,x-recref-tm-b,x-recref-gm-b,x-recref-gv-b,x-recref-gu-b,x-recref-iv-b,x-recref-iu-b,mf,x-recref-tlv-a,x-recref-tlu-a,x-recref-tgv-a,x-recref-tgu-a,x-recref-tm-a,x-recref-gm-a,x-recref-gv-a,x-recref-gu-a,x-recref-iv-a,x-recref-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRecRef_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-recref-tlv-p,x-recref-tlu-p,x-recref-tgv-p,x-recref-tgu-p,x-recref-tm-p,x-recref-gm-p,x-recref-gv-p,x-recref-gu-p,x-recref-iv-p,x-recref-iu-p,mf,x-recref-tlv-b,x-recref-tlu-b,x-recref-tgv-b,x-recref-tgu-b,x-recref-tm-b,x-recref-gm-b,x-recref-gv-b,x-recref-gu-b,x-recref-iv-b,x-recref-iu-b,ml,x-recref-tlv-a,x-recref-tlu-a,x-recref-tgv-a,x-recref-tgu-a,x-recref-tm-a,x-recref-gm-a,x-recref-gv-a,x-recref-gu-a,x-recref-iv-a,x-recref-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRecRef_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-recref-tlv-p,x-recref-tlu-p,x-recref-tgv-p,x-recref-tgu-p,x-recref-tm-p,x-recref-gm-p,x-recref-gv-p,x-recref-gu-p,x-recref-iv-p,x-recref-iu-p,mf,x-recref-tlv-b,x-recref-tlu-b,x-recref-tgv-b,x-recref-tgu-b,x-recref-tm-b,x-recref-gm-b,x-recref-gv-b,x-recref-gu-b,x-recref-iv-b,x-recref-iu-b,mf,x-recref-tlv-a,x-recref-tlu-a,x-recref-tgv-a,x-recref-tgu-a,x-recref-tm-a,x-recref-gm-a,x-recref-gv-a,x-recref-gu-a,x-recref-iv-a,x-recref-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindRecRef_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-recref-tlv-p,x-recref-tlu-p,x-recref-tgv-p,x-recref-tgu-p,x-recref-tm-p,x-recref-gm-p,x-recref-gv-p,x-recref-gu-p,x-recref-iv-p,x-recref-iu-p,mf,x-recref-tlv-b,x-recref-tlu-b,x-recref-tgv-b,x-recref-tgu-b,x-recref-tm-b,x-recref-gm-b,x-recref-gv-b,x-recref-gu-b,x-recref-iv-b,x-recref-iu-b,ml,x-recref-tlv-a,x-recref-tlu-a,x-recref-tgv-a,x-recref-tgu-a,x-recref-tm-a,x-recref-gm-a,x-recref-gv-a,x-recref-gu-a,x-recref-iv-a,x-recref-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindTransfer_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-transfer-tlv-p,w-transfer-tlu-p,w-transfer-tgv-p,w-transfer-tgu-p,w-transfer-tm-p,w-transfer-gm-p,w-transfer-gv-p,w-transfer-gu-p,w-transfer-iv-p,w-transfer-iu-p,mf,w-transfer-tlv-b,w-transfer-tlu-b,w-transfer-tgv-b,w-transfer-tgu-b,w-transfer-tm-b,w-transfer-gm-b,w-transfer-gv-b,w-transfer-gu-b,w-transfer-iv-b,w-transfer-iu-b,mf,w-transfer-tlv-a,w-transfer-tlu-a,w-transfer-tgv-a,w-transfer-tgu-a,w-transfer-tm-a,w-transfer-gm-a,w-transfer-gv-a,w-transfer-gu-a,w-transfer-iv-a,w-transfer-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindTransfer_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-transfer-tlv-p,w-transfer-tlu-p,w-transfer-tgv-p,w-transfer-tgu-p,w-transfer-tm-p,w-transfer-gm-p,w-transfer-gv-p,w-transfer-gu-p,w-transfer-iv-p,w-transfer-iu-p,mf,w-transfer-tlv-b,w-transfer-tlu-b,w-transfer-tgv-b,w-transfer-tgu-b,w-transfer-tm-b,w-transfer-gm-b,w-transfer-gv-b,w-transfer-gu-b,w-transfer-iv-b,w-transfer-iu-b,ml,w-transfer-tlv-a,w-transfer-tlu-a,w-transfer-tgv-a,w-transfer-tgu-a,w-transfer-tm-a,w-transfer-gm-a,w-transfer-gv-a,w-transfer-gu-a,w-transfer-iv-a,w-transfer-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindTransfer_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-transfer-tlv-p,w-transfer-tlu-p,w-transfer-tgv-p,w-transfer-tgu-p,w-transfer-tm-p,w-transfer-gm-p,w-transfer-gv-p,w-transfer-gu-p,w-transfer-iv-p,w-transfer-iu-p,mf,w-transfer-tlv-b,w-transfer-tlu-b,w-transfer-tgv-b,w-transfer-tgu-b,w-transfer-tm-b,w-transfer-gm-b,w-transfer-gv-b,w-transfer-gu-b,w-transfer-iv-b,w-transfer-iu-b,mf,w-transfer-tlv-a,w-transfer-tlu-a,w-transfer-tgv-a,w-transfer-tgu-a,w-transfer-tm-a,w-transfer-gm-a,w-transfer-gv-a,w-transfer-gu-a,w-transfer-iv-a,w-transfer-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindTransfer_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-transfer-tlv-p,w-transfer-tlu-p,w-transfer-tgv-p,w-transfer-tgu-p,w-transfer-tm-p,w-transfer-gm-p,w-transfer-gv-p,w-transfer-gu-p,w-transfer-iv-p,w-transfer-iu-p,mf,w-transfer-tlv-b,w-transfer-tlu-b,w-transfer-tgv-b,w-transfer-tgu-b,w-transfer-tm-b,w-transfer-gm-b,w-transfer-gv-b,w-transfer-gu-b,w-transfer-iv-b,w-transfer-iu-b,ml,w-transfer-tlv-a,w-transfer-tlu-a,w-transfer-tgv-a,w-transfer-tgu-a,w-transfer-tm-a,w-transfer-gm-a,w-transfer-gv-a,w-transfer-gu-a,w-transfer-iv-a,w-transfer-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindTransfer_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-transfer-tlv-p,x-transfer-tlu-p,x-transfer-tgv-p,x-transfer-tgu-p,x-transfer-tm-p,x-transfer-gm-p,x-transfer-gv-p,x-transfer-gu-p,x-transfer-iv-p,x-transfer-iu-p,mf,x-transfer-tlv-b,x-transfer-tlu-b,x-transfer-tgv-b,x-transfer-tgu-b,x-transfer-tm-b,x-transfer-gm-b,x-transfer-gv-b,x-transfer-gu-b,x-transfer-iv-b,x-transfer-iu-b,mf,x-transfer-tlv-a,x-transfer-tlu-a,x-transfer-tgv-a,x-transfer-tgu-a,x-transfer-tm-a,x-transfer-gm-a,x-transfer-gv-a,x-transfer-gu-a,x-transfer-iv-a,x-transfer-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindTransfer_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-transfer-tlv-p,x-transfer-tlu-p,x-transfer-tgv-p,x-transfer-tgu-p,x-transfer-tm-p,x-transfer-gm-p,x-transfer-gv-p,x-transfer-gu-p,x-transfer-iv-p,x-transfer-iu-p,mf,x-transfer-tlv-b,x-transfer-tlu-b,x-transfer-tgv-b,x-transfer-tgu-b,x-transfer-tm-b,x-transfer-gm-b,x-transfer-gv-b,x-transfer-gu-b,x-transfer-iv-b,x-transfer-iu-b,ml,x-transfer-tlv-a,x-transfer-tlu-a,x-transfer-tgv-a,x-transfer-tgu-a,x-transfer-tm-a,x-transfer-gm-a,x-transfer-gv-a,x-transfer-gu-a,x-transfer-iv-a,x-transfer-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindTransfer_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-transfer-tlv-p,x-transfer-tlu-p,x-transfer-tgv-p,x-transfer-tgu-p,x-transfer-tm-p,x-transfer-gm-p,x-transfer-gv-p,x-transfer-gu-p,x-transfer-iv-p,x-transfer-iu-p,mf,x-transfer-tlv-b,x-transfer-tlu-b,x-transfer-tgv-b,x-transfer-tgu-b,x-transfer-tm-b,x-transfer-gm-b,x-transfer-gv-b,x-transfer-gu-b,x-transfer-iv-b,x-transfer-iu-b,mf,x-transfer-tlv-a,x-transfer-tlu-a,x-transfer-tgv-a,x-transfer-tgu-a,x-transfer-tm-a,x-transfer-gm-a,x-transfer-gv-a,x-transfer-gu-a,x-transfer-iv-a,x-transfer-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindTransfer_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-transfer-tlv-p,x-transfer-tlu-p,x-transfer-tgv-p,x-transfer-tgu-p,x-transfer-tm-p,x-transfer-gm-p,x-transfer-gv-p,x-transfer-gu-p,x-transfer-iv-p,x-transfer-iu-p,mf,x-transfer-tlv-b,x-transfer-tlu-b,x-transfer-tgv-b,x-transfer-tgu-b,x-transfer-tm-b,x-transfer-gm-b,x-transfer-gv-b,x-transfer-gu-b,x-transfer-iv-b,x-transfer-iu-b,ml,x-transfer-tlv-a,x-transfer-tlu-a,x-transfer-tgv-a,x-transfer-tgu-a,x-transfer-tm-a,x-transfer-gm-a,x-transfer-gv-a,x-transfer-gu-a,x-transfer-iv-a,x-transfer-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindClearInit_Mem_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-clearinit-tlv-p,w-clearinit-tlu-p,w-clearinit-tgv-p,w-clearinit-tgu-p,w-clearinit-tm-p,w-clearinit-gm-p,w-clearinit-gv-p,w-clearinit-gu-p,w-clearinit-iv-p,w-clearinit-iu-p,mf,w-clearinit-tlv-b,w-clearinit-tlu-b,w-clearinit-tgv-b,w-clearinit-tgu-b,w-clearinit-tm-b,w-clearinit-gm-b,w-clearinit-gv-b,w-clearinit-gu-b,w-clearinit-iv-b,w-clearinit-iu-b,mf,w-clearinit-tlv-a,w-clearinit-tlu-a,w-clearinit-tgv-a,w-clearinit-tgu-a,w-clearinit-tm-a,w-clearinit-gm-a,w-clearinit-gv-a,w-clearinit-gu-a,w-clearinit-iv-a,w-clearinit-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindClearInit_Mem_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,w-clearinit-tlv-p,w-clearinit-tlu-p,w-clearinit-tgv-p,w-clearinit-tgu-p,w-clearinit-tm-p,w-clearinit-gm-p,w-clearinit-gv-p,w-clearinit-gu-p,w-clearinit-iv-p,w-clearinit-iu-p,mf,w-clearinit-tlv-b,w-clearinit-tlu-b,w-clearinit-tgv-b,w-clearinit-tgu-b,w-clearinit-tm-b,w-clearinit-gm-b,w-clearinit-gv-b,w-clearinit-gu-b,w-clearinit-iv-b,w-clearinit-iu-b,ml,w-clearinit-tlv-a,w-clearinit-tlu-a,w-clearinit-tgv-a,w-clearinit-tgu-a,w-clearinit-tm-a,w-clearinit-gm-a,w-clearinit-gv-a,w-clearinit-gu-a,w-clearinit-iv-a,w-clearinit-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindClearInit_Mem_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-clearinit-tlv-p,w-clearinit-tlu-p,w-clearinit-tgv-p,w-clearinit-tgu-p,w-clearinit-tm-p,w-clearinit-gm-p,w-clearinit-gv-p,w-clearinit-gu-p,w-clearinit-iv-p,w-clearinit-iu-p,mf,w-clearinit-tlv-b,w-clearinit-tlu-b,w-clearinit-tgv-b,w-clearinit-tgu-b,w-clearinit-tm-b,w-clearinit-gm-b,w-clearinit-gv-b,w-clearinit-gu-b,w-clearinit-iv-b,w-clearinit-iu-b,mf,w-clearinit-tlv-a,w-clearinit-tlu-a,w-clearinit-tgv-a,w-clearinit-tgu-a,w-clearinit-tm-a,w-clearinit-gm-a,w-clearinit-gv-a,w-clearinit-gu-a,w-clearinit-iv-a,w-clearinit-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindClearInit_Mem_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'w-clearinit-tlv-p,w-clearinit-tlu-p,w-clearinit-tgv-p,w-clearinit-tgu-p,w-clearinit-tm-p,w-clearinit-gm-p,w-clearinit-gv-p,w-clearinit-gu-p,w-clearinit-iv-p,w-clearinit-iu-p,mf,w-clearinit-tlv-b,w-clearinit-tlu-b,w-clearinit-tgv-b,w-clearinit-tgu-b,w-clearinit-tm-b,w-clearinit-gm-b,w-clearinit-gv-b,w-clearinit-gu-b,w-clearinit-iv-b,w-clearinit-iu-b,ml,w-clearinit-tlv-a,w-clearinit-tlu-a,w-clearinit-tgv-a,w-clearinit-tgu-a,w-clearinit-tm-a,w-clearinit-gm-a,w-clearinit-gv-a,w-clearinit-gu-a,w-clearinit-iv-a,w-clearinit-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindClearInit_Db_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-clearinit-tlv-p,x-clearinit-tlu-p,x-clearinit-tgv-p,x-clearinit-tgu-p,x-clearinit-tm-p,x-clearinit-gm-p,x-clearinit-gv-p,x-clearinit-gu-p,x-clearinit-iv-p,x-clearinit-iu-p,mf,x-clearinit-tlv-b,x-clearinit-tlu-b,x-clearinit-tgv-b,x-clearinit-tgu-b,x-clearinit-tm-b,x-clearinit-gm-b,x-clearinit-gv-b,x-clearinit-gu-b,x-clearinit-iv-b,x-clearinit-iu-b,mf,x-clearinit-tlv-a,x-clearinit-tlu-a,x-clearinit-tgv-a,x-clearinit-tgu-a,x-clearinit-tm-a,x-clearinit-gm-a,x-clearinit-gv-a,x-clearinit-gu-a,x-clearinit-iv-a,x-clearinit-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindClearInit_Db_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,x-clearinit-tlv-p,x-clearinit-tlu-p,x-clearinit-tgv-p,x-clearinit-tgu-p,x-clearinit-tm-p,x-clearinit-gm-p,x-clearinit-gv-p,x-clearinit-gu-p,x-clearinit-iv-p,x-clearinit-iu-p,mf,x-clearinit-tlv-b,x-clearinit-tlu-b,x-clearinit-tgv-b,x-clearinit-tgu-b,x-clearinit-tm-b,x-clearinit-gm-b,x-clearinit-gv-b,x-clearinit-gu-b,x-clearinit-iv-b,x-clearinit-iu-b,ml,x-clearinit-tlv-a,x-clearinit-tlu-a,x-clearinit-tgv-a,x-clearinit-tgu-a,x-clearinit-tm-a,x-clearinit-gm-a,x-clearinit-gv-a,x-clearinit-gu-a,x-clearinit-iv-a,x-clearinit-iu-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindClearInit_Db_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-clearinit-tlv-p,x-clearinit-tlu-p,x-clearinit-tgv-p,x-clearinit-tgu-p,x-clearinit-tm-p,x-clearinit-gm-p,x-clearinit-gv-p,x-clearinit-gu-p,x-clearinit-iv-p,x-clearinit-iu-p,mf,x-clearinit-tlv-b,x-clearinit-tlu-b,x-clearinit-tgv-b,x-clearinit-tgu-b,x-clearinit-tm-b,x-clearinit-gm-b,x-clearinit-gv-b,x-clearinit-gu-b,x-clearinit-iv-b,x-clearinit-iu-b,mf,x-clearinit-tlv-a,x-clearinit-tlu-a,x-clearinit-tgv-a,x-clearinit-tgu-a,x-clearinit-tm-a,x-clearinit-gm-a,x-clearinit-gv-a,x-clearinit-gu-a,x-clearinit-iv-a,x-clearinit-iu-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_KindClearInit_Db_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'x-clearinit-tlv-p,x-clearinit-tlu-p,x-clearinit-tgv-p,x-clearinit-tgu-p,x-clearinit-tm-p,x-clearinit-gm-p,x-clearinit-gv-p,x-clearinit-gu-p,x-clearinit-iv-p,x-clearinit-iu-p,mf,x-clearinit-tlv-b,x-clearinit-tlu-b,x-clearinit-tgv-b,x-clearinit-tgu-b,x-clearinit-tm-b,x-clearinit-gm-b,x-clearinit-gv-b,x-clearinit-gu-b,x-clearinit-iv-b,x-clearinit-iu-b,ml,x-clearinit-tlv-a,x-clearinit-tlu-a,x-clearinit-tgv-a,x-clearinit-tgu-a,x-clearinit-tm-a,x-clearinit-gm-a,x-clearinit-gv-a,x-clearinit-gu-a,x-clearinit-iv-a,x-clearinit-iu-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=19 u=13;');
        Observer.Expect('caller rows', 'after v=19 u=13');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=19 u=13 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Order_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Order', 'commit,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Order_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Order', 'commit,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Order_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Order', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Order_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Order', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Order_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Order', 'commit,all-x-p,mf,all-x-b,mf,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Order_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Order', 'commit,all-x-p,mf,all-x-b,ml,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Order_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Order', 'all-x-p,mf,all-x-b,mf,all-x-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Order_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Order', 'all-x-p,mf,all-x-b,ml,all-x-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Order] count=1 name=o1;after v=145 u=97;');
        Observer.Expect('caller rows', 'after v=145 u=97');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=145 u=97 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Invoice_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Invoice_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Invoice_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Invoice_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Invoice_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,all-x-p,mf,all-x-b,mf,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Invoice_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'commit,all-x-p,mf,all-x-b,ml,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Invoice_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'all-x-p,mf,all-x-b,mf,all-x-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_Invoice_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'Invoice', 'all-x-p,mf,all-x-b,ml,all-x-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Invoice] count=2 name=i1;after v=145 u=97;');
        Observer.Expect('caller rows', 'after v=145 u=97');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=145 u=97 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_CreditMemo_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'CreditMemo', 'commit,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_CreditMemo_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'CreditMemo', 'commit,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_CreditMemo_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'CreditMemo', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_CreditMemo_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'CreditMemo', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_CreditMemo_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'CreditMemo', 'commit,all-x-p,mf,all-x-b,mf,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_CreditMemo_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'CreditMemo', 'commit,all-x-p,mf,all-x-b,ml,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_CreditMemo_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'CreditMemo', 'all-x-p,mf,all-x-b,mf,all-x-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_CreditMemo_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'CreditMemo', 'all-x-p,mf,all-x-b,ml,all-x-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Credit Memo] count=1 name=c1;after v=145 u=97;');
        Observer.Expect('caller rows', 'after v=145 u=97');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=145 u=97 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_ReturnOrder_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'ReturnOrder', 'commit,mf,mf,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_ReturnOrder_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'ReturnOrder', 'commit,mf,ml,err', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_ReturnOrder_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'ReturnOrder', 'mf,mf', true);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_ReturnOrder_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'ReturnOrder', 'mf,ml', true);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;after v=1 u=1;');
        Observer.Expect('write log', '');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_ReturnOrder_AllDb_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'ReturnOrder', 'commit,all-x-p,mf,all-x-b,mf,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_ReturnOrder_AllDb_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'ReturnOrder', 'commit,all-x-p,mf,all-x-b,ml,all-x-a,err', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;after v=1 u=1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_ReturnOrder_AllDb_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'ReturnOrder', 'all-x-p,mf,all-x-b,mf,all-x-a', false);
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GWH V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;');
        Observer.Expect('caller rows', 'after v=1 u=1');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=1 u=1 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

    [Test]
    procedure WH_Post_ReturnOrder_AllDb_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'Post', 'ReturnOrder', 'all-x-p,mf,all-x-b,ml,all-x-a', false);
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('run log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g2=[Doc Kind: Return Order] count=1 name=r1;after v=145 u=97;');
        Observer.Expect('caller rows', 'after v=145 u=97');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 d=5 v=145 u=97 v1=v1/10 u1=u1/20');
        Observer.Verify();
    end;

}

