// Fixtures of "LT VTM Src Tests" (96982): each source of `V := <temporary record>` and each taker of V.
// Takers: 1 `W := V`, 2 by-value Variant parameter, 3 by-value Record parameter, 4 by-value Variant event parameter,
//   5 the source itself as a by-value Variant argument (no V).
// States: 0 no rows, 1 two rows in the source before the assignment, 2 one row written through V before the taker.

table 96980 "LT VTM Src Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Trig; Integer)
        {
            trigger OnValidate()
            var
                Run: Codeunit "LT VTM Src Run";
                Obs: Codeunit "LT VTM Src Obs";
                Log: Codeunit "LT VTM Src Log";
                V: Variant;
            begin
                if Log.State() = 1 then
                    Obs.Fill(Rec);
                if Log.Taker() = 5 then begin
                    Log.SetResult(Obs.TakeVar(Rec) + ' s=' + Format(Rec.Count()));
                    exit;
                end;
                V := Rec;
                Log.SetResult(Run.Steps(V, Rec, true, Log.Taker(), Log.State()));
            end;
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure FromMethod(Taker: Integer; State: Integer): Text
    var
        Run: Codeunit "LT VTM Src Run";
        Obs: Codeunit "LT VTM Src Obs";
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(Rec);
        if Taker = 5 then
            exit(Obs.TakeVar(Rec) + ' s=' + Format(Rec.Count()));
        V := Rec;
        exit(Run.Steps(V, Rec, true, Taker, State));
    end;

    procedure MoveRec(var V: Variant)
    begin
        V := Rec;
    end;
}

codeunit 96980 "LT VTM Src Log"
{
    SingleInstance = true;

    var
        TakerNo: Integer;
        StateNo: Integer;
        ResultText: Text;

    procedure Start(NewTaker: Integer; NewState: Integer)
    begin
        TakerNo := NewTaker;
        StateNo := NewState;
        ResultText := '';
    end;

    procedure Taker(): Integer
    begin
        exit(TakerNo);
    end;

    procedure State(): Integer
    begin
        exit(StateNo);
    end;

    procedure SetResult(NewResult: Text)
    begin
        ResultText := NewResult;
    end;

    procedure Result(): Text
    begin
        exit(ResultText);
    end;
}

codeunit 96983 "LT VTM Src Obs"
{
    // Rows of the record a Variant holds, read through a RecordRef.
    procedure CV(var V: Variant): Integer
    var
        R: RecordRef;
    begin
        R.GetTable(V);
        exit(R.Count());
    end;

    procedure Ins(var V: Variant; NewId: Integer)
    var
        R: RecordRef;
    begin
        R.GetTable(V);
        R.Init();
        R.Field(1).Value := NewId;
        R.Insert();
    end;

    procedure InsRec(var R: Record "LT VTM Src Row" temporary; NewId: Integer)
    begin
        R.Init();
        R.Id := NewId;
        R.Insert();
    end;

    procedure Fill(var R: Record "LT VTM Src Row" temporary)
    begin
        InsRec(R, 1);
        InsRec(R, 2);
    end;

    procedure TakeVar(P: Variant): Text
    var
        T: Text;
    begin
        T := 'in=' + Format(CV(P));
        Ins(P, 41);
        exit(T + ' in+=' + Format(CV(P)));
    end;

    procedure TakeRec(P: Record "LT VTM Src Row" temporary): Text
    var
        T: Text;
    begin
        T := 'in=' + Format(P.Count());
        InsRec(P, 41);
        exit(T + ' in+=' + Format(P.Count()));
    end;

    procedure TakeEvent(P: Variant): Text
    var
        T: Text;
    begin
        OnByValue(P, T);
        exit(T);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnByValue(P: Variant; var T: Text)
    begin
    end;
}

codeunit 96984 "LT VTM Src Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT VTM Src Obs", OnByValue, '', false, false)]
    local procedure Handle(P: Variant; var T: Text)
    var
        Obs: Codeunit "LT VTM Src Obs";
    begin
        T := Obs.TakeVar(P);
    end;
}

codeunit 96981 "LT VTM Src Run"
{
    var
        Obs: Codeunit "LT VTM Src Obs";
        Glob: Record "LT VTM Src Row" temporary;
        NamedText: Text;

    // The steps after `V := <source>`. Src is the source record; HasSrc is false where no record is left to read.
    procedure Steps(var V: Variant; var Src: Record "LT VTM Src Row" temporary; HasSrc: Boolean; Taker: Integer; State: Integer) T: Text
    var
        W: Variant;
    begin
        if State = 2 then
            Obs.Ins(V, 31);
        T := 'v=' + Format(Obs.CV(V));
        case Taker of
            1:
                begin
                    W := V;
                    T += ' w=' + Format(Obs.CV(W));
                    Obs.Ins(W, 41);
                    T += ' insW(w=' + Format(Obs.CV(W)) + ' v=' + Format(Obs.CV(V)) + SrcCount(Src, HasSrc) + ')';
                    Obs.Ins(V, 51);
                    T += ' insV(w=' + Format(Obs.CV(W)) + ' v=' + Format(Obs.CV(V)) + SrcCount(Src, HasSrc) + ')';
                    if HasSrc then begin
                        Obs.InsRec(Src, 61);
                        T += ' insS(w=' + Format(Obs.CV(W)) + ' v=' + Format(Obs.CV(V)) + SrcCount(Src, HasSrc) + ')';
                    end;
                end;
            2, 3, 4:
                begin
                    case Taker of
                        2:
                            T += ' ' + Obs.TakeVar(V);
                        3:
                            T += ' ' + Obs.TakeRec(V);
                        4:
                            T += ' ' + Obs.TakeEvent(V);
                    end;
                    T += ' back(v=' + Format(Obs.CV(V)) + SrcCount(Src, HasSrc) + ')';
                    Obs.Ins(V, 51);
                    T += ' insV(v=' + Format(Obs.CV(V)) + SrcCount(Src, HasSrc) + ')';
                    if HasSrc then begin
                        Obs.InsRec(Src, 61);
                        T += ' insS(v=' + Format(Obs.CV(V)) + SrcCount(Src, HasSrc) + ')';
                    end;
                end;
        end;
    end;

    local procedure SrcCount(var Src: Record "LT VTM Src Row" temporary; HasSrc: Boolean): Text
    begin
        if HasSrc then
            exit(' s=' + Format(Src.Count()));
        exit('');
    end;

    procedure FromLocal(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(Tmp);
        if Taker = 5 then
            exit(Obs.TakeVar(Tmp) + SrcCount(Tmp, true));
        V := Tmp;
        exit(Steps(V, Tmp, true, Taker, State));
    end;

    procedure FromGlobal(Taker: Integer; State: Integer): Text
    var
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(Glob);
        if Taker = 5 then
            exit(Obs.TakeVar(Glob) + SrcCount(Glob, true));
        V := Glob;
        exit(Steps(V, Glob, true, Taker, State));
    end;

    procedure FromByValueParameter(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        exit(ByValueFilledByCallee(Tmp, Taker, State));
    end;

    local procedure ByValueFilledByCallee(P: Record "LT VTM Src Row" temporary; Taker: Integer; State: Integer): Text
    var
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(P);
        if Taker = 5 then
            exit(Obs.TakeVar(P) + SrcCount(P, true));
        V := P;
        exit(Steps(V, P, true, Taker, State));
    end;

    procedure FromByValueParameterFilledByCaller(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        if State = 1 then
            Obs.Fill(Tmp);
        exit(ByValueFilledByCaller(Tmp, Taker, State));
    end;

    local procedure ByValueFilledByCaller(P: Record "LT VTM Src Row" temporary; Taker: Integer; State: Integer): Text
    var
        V: Variant;
    begin
        if Taker = 5 then
            exit(Obs.TakeVar(P) + SrcCount(P, true));
        V := P;
        exit(Steps(V, P, true, Taker, State));
    end;

    procedure FromVarParameter(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        exit(ByVar(Tmp, Taker, State));
    end;

    local procedure ByVar(var P: Record "LT VTM Src Row" temporary; Taker: Integer; State: Integer): Text
    var
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(P);
        if Taker = 5 then
            exit(Obs.TakeVar(P) + SrcCount(P, true));
        V := P;
        exit(Steps(V, P, true, Taker, State));
    end;

    procedure FromArrayElement(Taker: Integer; State: Integer): Text
    var
        Arr: array[2] of Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(Arr[1]);
        if Taker = 5 then
            exit(Obs.TakeVar(Arr[1]) + SrcCount(Arr[1], true));
        V := Arr[1];
        exit(Steps(V, Arr[1], true, Taker, State));
    end;

    local procedure GlobalRecord(): Record "LT VTM Src Row" temporary
    begin
        exit(Glob);
    end;

    local procedure LocalRecord(State: Integer): Record "LT VTM Src Row" temporary
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        if State = 1 then
            Obs.Fill(Tmp);
        exit(Tmp);
    end;

    local procedure GlobalVariant(): Variant
    begin
        exit(Glob);
    end;

    local procedure LocalVariant(State: Integer): Variant
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        if State = 1 then
            Obs.Fill(Tmp);
        exit(Tmp);
    end;

    procedure FromRecordResultOfGlobal(Taker: Integer; State: Integer): Text
    var
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(Glob);
        if Taker = 5 then
            exit(Obs.TakeVar(GlobalRecord()) + SrcCount(Glob, true));
        V := GlobalRecord();
        exit(Steps(V, Glob, true, Taker, State));
    end;

    procedure FromRecordResultOfLocal(Taker: Integer; State: Integer): Text
    var
        None: Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        if Taker = 5 then
            exit(Obs.TakeVar(LocalRecord(State)));
        V := LocalRecord(State);
        exit(Steps(V, None, false, Taker, State));
    end;

    procedure FromVariantResultOfGlobal(Taker: Integer; State: Integer): Text
    var
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(Glob);
        if Taker = 5 then
            exit(Obs.TakeVar(GlobalVariant()) + SrcCount(Glob, true));
        V := GlobalVariant();
        exit(Steps(V, Glob, true, Taker, State));
    end;

    procedure FromVariantResultOfLocal(Taker: Integer; State: Integer): Text
    var
        None: Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        if Taker = 5 then
            exit(Obs.TakeVar(LocalVariant(State)));
        V := LocalVariant(State);
        exit(Steps(V, None, false, Taker, State));
    end;

    procedure FromNamedReturnValue(Taker: Integer; State: Integer): Text
    begin
        Named(Taker, State);
        exit(NamedText);
    end;

    local procedure Named(Taker: Integer; State: Integer) R: Record "LT VTM Src Row" temporary
    var
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(R);
        if Taker = 5 then begin
            NamedText := Obs.TakeVar(R) + SrcCount(R, true);
            exit;
        end;
        V := R;
        NamedText := Steps(V, R, true, Taker, State);
    end;

    procedure FromTernary(Taker: Integer; State: Integer): Text
    var
        A: Record "LT VTM Src Row" temporary;
        B: Record "LT VTM Src Row" temporary;
        V: Variant;
        First: Boolean;
    begin
        First := true;
        if State = 1 then
            Obs.Fill(A);
        if Taker = 5 then
            exit(Obs.TakeVar(First ? A : B) + SrcCount(A, true));
        V := First ? A : B;
        exit(Steps(V, A, true, Taker, State));
    end;

    procedure FromTableMethod(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        exit(Tmp.FromMethod(Taker, State));
    end;

    procedure FromTableTrigger(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
        Log: Codeunit "LT VTM Src Log";
    begin
        Log.Start(Taker, State);
        Tmp.Validate(Trig, 1);
        exit(Log.Result());
    end;

    procedure FromPageRec(Taker: Integer; State: Integer): Text
    var
        Log: Codeunit "LT VTM Src Log";
        P: TestPage "LT VTM Src Temp Page";
    begin
        Log.Start(Taker, State);
        P.OpenView();
        P.Close();
        exit(Log.Result());
    end;

    procedure FromProtectedVariableOfBasePage(Taker: Integer; State: Integer): Text
    var
        Log: Codeunit "LT VTM Src Log";
        P: TestPage "LT VTM Src Base Page";
    begin
        Log.Start(Taker, State);
        P.OpenView();
        P.Close();
        exit(Log.Result());
    end;
}

page 96987 "LT VTM Src Temp Page"
{
    PageType = List;
    SourceTable = "LT VTM Src Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Run: Codeunit "LT VTM Src Run";
        Obs: Codeunit "LT VTM Src Obs";
        Log: Codeunit "LT VTM Src Log";
        V: Variant;
    begin
        if Log.State() = 1 then
            Obs.Fill(Rec);
        if Log.Taker() = 5 then begin
            Log.SetResult(Obs.TakeVar(Rec) + ' s=' + Format(Rec.Count()));
            exit;
        end;
        V := Rec;
        Log.SetResult(Run.Steps(V, Rec, true, Log.Taker(), Log.State()));
    end;
}

page 96988 "LT VTM Src Base Page"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
        }
    }

    protected var
        Guarded: Record "LT VTM Src Row" temporary;
}

pageextension 96980 "LT VTM Src Base Page Ext" extends "LT VTM Src Base Page"
{
    trigger OnOpenPage()
    var
        Run: Codeunit "LT VTM Src Run";
        Obs: Codeunit "LT VTM Src Obs";
        Log: Codeunit "LT VTM Src Log";
        V: Variant;
    begin
        if Log.State() = 1 then
            Obs.Fill(Guarded);
        if Log.Taker() = 5 then begin
            Log.SetResult(Obs.TakeVar(Guarded) + ' s=' + Format(Guarded.Count()));
            exit;
        end;
        V := Guarded;
        Log.SetResult(Run.Steps(V, Guarded, true, Log.Taker(), Log.State()));
    end;
}

// The result of a procedure that returns a Variant held in a global, used without an assignment to another Variant.
codeunit 96985 "LT VTM Src Held"
{
    var
        Obs: Codeunit "LT VTM Src Obs";
        G: Variant;

    local procedure Held(): Variant
    begin
        exit(G);
    end;

    local procedure OneRow(): Variant
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        Obs.InsRec(Tmp, 1);
        exit(Tmp);
    end;

    // FromRecord: G is assigned an empty temporary record, then one row is written through G.
    // Otherwise G takes a result that holds one row.
    local procedure Prepare(FromRecord: Boolean)
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        if not FromRecord then begin
            G := OneRow();
            exit;
        end;
        G := Tmp;
        Obs.Ins(G, 1);
    end;

    procedure Use(FromRecord: Boolean; How: Integer): Text
    var
        R: RecordRef;
        Rec2: Record "LT VTM Src Row" temporary;
        T: Text;
    begin
        Prepare(FromRecord);
        case How of
            1:
                begin
                    R.GetTable(Held());
                    T := 'got=' + Format(R.Count());
                end;
            2:
                T := Obs.TakeVar(Held());
            3:
                begin
                    R.GetTable(Held());
                    R.Init();
                    R.Field(1).Value := 77;
                    R.Insert();
                    T := 'got=' + Format(R.Count());
                end;
            4:
                begin
                    Rec2 := Held();
                    T := 'rec=' + Format(Rec2.Count());
                end;
            5:
                begin
                    Rec2.Copy(Held(), true);
                    T := 'copy=' + Format(Rec2.Count());
                end;
        end;
        exit(T + ' g=' + Format(Obs.CV(G)));
    end;
}
