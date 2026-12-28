// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures of codeunits 96956 and 96957 (LTVTMMoveTests.Codeunit.al, LTVTMStateTests.Codeunit.al): own tables 96950-96952,
//   interface, helper codeunits 96950-96955, page 96950 and report 96950. They build a temporary record into a Variant, move
//   that Variant in every holder and form, and describe what each side then sees as one text.

table 96950 "LT VTM Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Amount) { }
    }
}

table 96951 "LT VTM Temp Type"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// Table trigger as holder: the trigger reports what it saw with an error, so no row is left behind.
table 96952 "LT VTM Trigger Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Builder: Codeunit "LT VTM Builder";
        Obs: Codeunit "LT VTM Obs";
        W: Variant;
        V: Variant;
    begin
        W := Builder.Build(3);
        V := W;
        Error(Obs.Two(V, W));
    end;
}

interface "LT VTM Src"
{
    procedure Build(N: Integer): Variant;
}

codeunit 96950 "LT VTM Builder" implements "LT VTM Src"
{
    var
        Held: Variant;
        Glob: Record "LT VTM Row" temporary;

    // N rows, a filter Id: 1..99 and the position on Id 2.
    procedure Build(N: Integer): Variant
    var
        Tmp: Record "LT VTM Row" temporary;
        i: Integer;
    begin
        for i := 1 to N do begin
            Tmp.Id := i;
            Tmp.Amount := 10 * i;
            Tmp.Insert();
        end;
        Tmp.SetRange(Id, 1, 99);
        Tmp.Get(2);
        exit(Tmp);
    end;

    // Four rows, a filter in group 2, a second key descending, two marks and MarkedOnly.
    procedure BuildState(): Variant
    var
        Tmp: Record "LT VTM Row" temporary;
        i: Integer;
    begin
        for i := 1 to 4 do begin
            Tmp.Id := i;
            Tmp.Amount := 100 - i;
            Tmp.Insert();
        end;
        Tmp.FilterGroup(2);
        Tmp.SetFilter(Id, '<>4');
        Tmp.FilterGroup(0);
        Tmp.SetCurrentKey(Amount);
        Tmp.Ascending(false);
        Tmp.Get(1);
        Tmp.Mark(true);
        Tmp.Get(3);
        Tmp.Mark(true);
        Tmp.MarkedOnly(true);
        exit(Tmp);
    end;

    procedure BuildTempType(): Variant
    var
        Tmp: Record "LT VTM Temp Type";
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Tmp.Insert();
        exit(Tmp);
    end;

    procedure Hold()
    begin
        Held := Build(3);
    end;

    procedure GetHeld(): Variant
    begin
        exit(Held);
    end;

    procedure HeldFacts(): Text
    var
        Obs: Codeunit "LT VTM Obs";
    begin
        exit(Obs.One(Held));
    end;

    procedure SeedGlob()
    begin
        Glob.Id := 1;
        Glob.Insert();
        Glob.Id := 2;
        Glob.Insert();
    end;

    procedure GetGlob(): Variant
    begin
        exit(Glob);
    end;

    procedure GlobCount(): Text
    begin
        exit(Format(Glob.Count()));
    end;

    procedure Echo(P: Variant): Variant
    begin
        exit(P);
    end;

    procedure EchoVar(var P: Variant): Variant
    begin
        exit(P);
    end;

    procedure ViaLocal(): Variant
    var
        W: Variant;
    begin
        W := Build(3);
        exit(W);
    end;
}

codeunit 96951 "LT VTM Obs"
{
    // Count, IsTemporary, the current Id and the view of the record a Variant holds.
    procedure One(V: Variant): Text
    var
        R: RecordRef;
    begin
        if not V.IsRecord() then
            exit('norec');
        R.GetTable(V);
        exit('n=' + Format(R.Count()) + ' t=' + Format(R.IsTemporary()) + ' pos=' + Format(R.Field(1).Value) + ' view=' + R.GetView(false));
    end;

    procedure N(V: Variant): Text
    var
        R: RecordRef;
    begin
        if not V.IsRecord() then
            exit('norec');
        R.GetTable(V);
        exit(Format(R.Count()));
    end;

    procedure Ins(V: Variant; NewId: Integer)
    var
        R: RecordRef;
    begin
        R.GetTable(V);
        R.Init();
        R.Field(1).Value := NewId;
        R.Insert();
    end;

    // NewV is the target of the move, OldV its source. Inserts through both, then clears OldV.
    procedure Two(var NewV: Variant; var OldV: Variant) T: Text
    begin
        T := 'new[' + One(NewV) + '] old[' + One(OldV) + ']';
        Ins(NewV, 11);
        T += ' insNew(old=' + N(OldV) + ',new=' + N(NewV) + ')';
        Ins(OldV, 12);
        T += ' insOld(new=' + N(NewV) + ',old=' + N(OldV) + ')';
        Clear(OldV);
        T += ' clrOld(new=' + N(NewV) + ')';
    end;
}

codeunit 96952 "LT VTM Events"
{
    [IntegrationEvent(false, false)]
    procedure OnRec(var TempRows: Record "LT VTM Row" temporary; var T: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVar(var V: Variant; var T: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnByValue(P: Variant; var T: Text)
    begin
    end;
}

codeunit 96953 "LT VTM Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT VTM Events", OnRec, '', false, false)]
    local procedure HandleRec(var TempRows: Record "LT VTM Row" temporary; var T: Text)
    var
        C: Integer;
    begin
        C := TempRows.Count();
        T += 'sub(n=' + Format(C) + ' f=' + TempRows.GetFilters() + ' pos=' + Format(TempRows.Id);
        TempRows.Id := 21;
        TempRows.Insert();
        TempRows.SetRange(Id, 21);
        T += ')';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT VTM Events", OnVar, '', false, false)]
    local procedure HandleVar(var V: Variant; var T: Text)
    var
        L: Variant;
        Obs: Codeunit "LT VTM Obs";
    begin
        L := V;
        T += 'subvar[' + Obs.One(L) + ']';
        Obs.Ins(L, 22);
        T += ' v=' + Obs.N(V);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT VTM Events", OnByValue, '', false, false)]
    local procedure HandleByValue(P: Variant; var T: Text)
    var
        Obs: Codeunit "LT VTM Obs";
    begin
        T += 'sub=' + Obs.N(P);
        Obs.Ins(P, 31);
        T += ' ins=' + Obs.N(P);
    end;
}

// A normal codeunit as holder. Move(M) runs one source or target form.
codeunit 96954 "LT VTM Holder"
{
    var
        B: Codeunit "LT VTM Builder";
        O: Codeunit "LT VTM Obs";
        E: Codeunit "LT VTM Events";
        G: Variant;
        G2: Variant;

    procedure Move(M: Integer) T: Text
    var
        W: Variant;
        V: Variant;
        A: array[2] of Variant;
        Src: Interface "LT VTM Src";
        L: Codeunit "LT VTM Builder";
        Tmp: Record "LT VTM Row" temporary;
        I: Integer;
    begin
        case M of
            0: // result of a procedure with a parameter, global codeunit variable
                begin
                    V := B.Build(3);
                    T := O.One(V);
                    O.Ins(V, 11);
                    T += ' ins=' + O.N(V);
                end;
            1: // local into local
                begin
                    W := B.Build(3);
                    V := W;
                    T := O.Two(V, W);
                end;
            2: // global into local
                begin
                    G := B.Build(3);
                    V := G;
                    T := O.Two(V, G);
                end;
            3: // by-value Variant parameter
                begin
                    W := B.Build(3);
                    T := ByVal(W);
                    T += ' callerAfter=' + O.N(W);
                end;
            4: // var Variant parameter
                begin
                    W := B.Build(3);
                    T := ByVar(W);
                    T += ' callerAfter=' + O.N(W);
                end;
            5: // array element into local
                begin
                    A[1] := B.Build(3);
                    V := A[1];
                    T := O.Two(V, A[1]);
                end;
            6: // local into array element
                begin
                    W := B.Build(3);
                    A[2] := W;
                    T := O.Two(A[2], W);
                end;
            7: // local into global
                begin
                    W := B.Build(3);
                    G2 := W;
                    T := O.Two(G2, W);
                end;
            8: // result of a local procedure without parameter
                begin
                    V := Mine();
                    T := O.One(V);
                end;
            9: // exit(global Variant) of another codeunit
                begin
                    B.Hold();
                    V := B.GetHeld();
                    T := O.One(V);
                    O.Ins(V, 11);
                    T += ' ins(held ' + B.HeldFacts() + ')';
                end;
            10: // interface method
                begin
                    Src := B;
                    V := Src.Build(3);
                    T := O.One(V);
                    O.Ins(V, 11);
                    T += ' ins=' + O.N(V);
                end;
            11: // result of a procedure of a local codeunit variable
                begin
                    V := L.Build(3);
                    T := O.One(V);
                end;
            12: // ternary of two locals
                begin
                    W := B.Build(3);
                    A[1] := B.Build(4);
                    V := (M = 12) ? W : A[1];
                    T := O.Two(V, W);
                end;
            13: // exit(by-value parameter)
                begin
                    W := B.Build(3);
                    V := B.Echo(W);
                    T := O.Two(V, W);
                end;
            14: // exit(var parameter)
                begin
                    W := B.Build(3);
                    V := B.EchoVar(W);
                    T := O.Two(V, W);
                end;
            15: // exit(local Variant), the source goes out of scope
                begin
                    V := B.ViaLocal();
                    T := O.One(V);
                    O.Ins(V, 11);
                    T += ' ins=' + O.N(V);
                end;
            16: // a temporary record variable passed to a Variant parameter and copied there
                begin
                    Tmp.Id := 1;
                    Tmp.Insert();
                    Tmp.Id := 2;
                    Tmp.Insert();
                    T := ByValInsert(Tmp);
                    T += ' tmpAfter=' + Format(Tmp.Count()) + ' tmpFilters=' + Tmp.GetFilters();
                end;
            17: // exit(global temporary record) of another codeunit
                begin
                    B.SeedGlob();
                    V := B.GetGlob();
                    T := O.One(V);
                    O.Ins(V, 11);
                    T += ' ins=' + O.N(V) + ' glob=' + B.GlobCount();
                end;
            18: // event with a var temporary record parameter
                begin
                    V := B.Build(3);
                    E.OnRec(V, T);
                    T += ' after[' + O.One(V) + ']';
                end;
            19: // moved, then the event: what the source sees
                begin
                    W := B.Build(3);
                    V := W;
                    E.OnRec(V, T);
                    T += ' V[' + O.One(V) + '] W[' + O.One(W) + ']';
                end;
            20: // event with a var Variant parameter
                begin
                    W := B.Build(3);
                    E.OnVar(W, T);
                    T += ' after=' + O.N(W);
                end;
            21: // filter group, key, order, marks
                begin
                    W := B.BuildState();
                    T := 'W[' + O.One(W) + ']';
                    V := W;
                    T += ' V[' + O.One(V) + ']';
                end;
            22: // TableType = Temporary
                begin
                    W := B.BuildTempType();
                    V := W;
                    T := O.Two(V, W);
                end;
            23: // the target holds an Integer, then a temporary record, then another one
                begin
                    I := 7;
                    V := I;
                    W := B.Build(3);
                    V := W;
                    T := O.One(V);
                    A[1] := B.Build(4);
                    V := A[1];
                    T += ' then[' + O.One(V) + '] W=' + O.N(W);
                end;
            24: // a chain; the source is reassigned, the rows deleted, a holder cleared
                begin
                    W := B.Build(3);
                    V := W;
                    A[1] := V;
                    W := 5;
                    T := 'V=' + O.N(V) + ' A=' + O.N(A[1]);
                    Empty(V);
                    T += ' emptied A=' + O.N(A[1]);
                    Clear(V);
                    T += ' clrV A=' + O.N(A[1]);
                end;
            25: // self assignment
                begin
                    W := B.Build(3);
                    W := W;
                    T := O.One(W);
                end;
        end;
    end;

    local procedure Empty(P: Variant)
    var
        R: RecordRef;
    begin
        R.GetTable(P);
        R.DeleteAll();
    end;

    local procedure Mine(): Variant
    begin
        exit(B.Build(3));
    end;

    local procedure ByVal(P: Variant) T: Text
    var
        V: Variant;
    begin
        V := P;
        T := O.Two(V, P);
    end;

    local procedure ByVar(var P: Variant) T: Text
    var
        V: Variant;
    begin
        V := P;
        T := O.Two(V, P);
    end;

    local procedure ByValInsert(P: Variant) T: Text
    var
        V: Variant;
    begin
        V := P;
        T := 'V[' + O.One(V) + ']';
        O.Ins(V, 11);
        T += ' ins(V=' + O.N(V) + ',P=' + O.N(P) + ')';
    end;
}

codeunit 96955 "LT VTM Single"
{
    SingleInstance = true;

    var
        B: Codeunit "LT VTM Builder";
        O: Codeunit "LT VTM Obs";
        G: Variant;

    procedure Move(M: Integer) T: Text
    var
        W: Variant;
        V: Variant;
    begin
        case M of
            0:
                begin
                    V := B.Build(3);
                    T := O.One(V);
                end;
            1:
                begin
                    W := B.Build(3);
                    V := W;
                    T := O.Two(V, W);
                end;
            3:
                begin
                    W := B.Build(3);
                    T := ByVal(W);
                end;
            7:
                begin
                    W := B.Build(3);
                    G := W;
                    T := O.Two(G, W);
                end;
        end;
    end;

    local procedure ByVal(P: Variant) T: Text
    var
        V: Variant;
    begin
        V := P;
        T := O.Two(V, P);
    end;
}

page 96950 "LT VTM Page"
{
    var
        B: Codeunit "LT VTM Builder";
        O: Codeunit "LT VTM Obs";
        G: Variant;

    procedure Build(): Variant
    begin
        exit(B.Build(3));
    end;

    procedure Move(M: Integer) T: Text
    var
        W: Variant;
        V: Variant;
    begin
        case M of
            0:
                begin
                    V := B.Build(3);
                    T := O.One(V);
                end;
            1:
                begin
                    W := B.Build(3);
                    V := W;
                    T := O.Two(V, W);
                end;
            3:
                begin
                    W := B.Build(3);
                    T := ByVal(W);
                end;
            7:
                begin
                    W := B.Build(3);
                    G := W;
                    T := O.Two(G, W);
                end;
        end;
    end;

    local procedure ByVal(P: Variant) T: Text
    var
        V: Variant;
    begin
        V := P;
        T := O.Two(V, P);
    end;
}

report 96950 "LT VTM Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    var
        B: Codeunit "LT VTM Builder";
        O: Codeunit "LT VTM Obs";
        G: Variant;

    trigger OnPreReport()
    var
        W: Variant;
        V: Variant;
    begin
        W := B.Build(3);
        V := W;
        Error(O.Two(V, W));
    end;

    procedure Build(): Variant
    begin
        exit(B.Build(3));
    end;

    procedure Move(M: Integer) T: Text
    var
        W: Variant;
        V: Variant;
    begin
        case M of
            0:
                begin
                    V := B.Build(3);
                    T := O.One(V);
                end;
            1:
                begin
                    W := B.Build(3);
                    V := W;
                    T := O.Two(V, W);
                end;
            3:
                begin
                    W := B.Build(3);
                    T := ByVal(W);
                end;
            7:
                begin
                    W := B.Build(3);
                    G := W;
                    T := O.Two(G, W);
                end;
        end;
    end;

    local procedure ByVal(P: Variant) T: Text
    var
        V: Variant;
    begin
        V := P;
        T := O.Two(V, P);
    end;
}
