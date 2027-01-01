// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures: UniFixtures.al, "Probe Observer"
// Helpers of "LT UNI Uses Tests" (UniUses.al): the `in` operator, the searches of a List of interfaces, event
// publishers with an interface or Variant parameter, and a codeunit used where a text is expected.
// Not measured: a codeunit as a format string. `E in [S]` with E of an
// extending interface, `S in L` with a List, `List.Contains`/`LastIndexOf` as statements and `SetFilter` or
// `Record.SetRange` with the interface itself do not compile.

codeunit 81722 "LT UNI In"
{
    var
        Obs: Codeunit "Probe Observer";
        A, B, A2 : Codeunit "LT UNI A";
        Bb: Codeunit "LT UNI B";
        C: Codeunit "LT UNI C";
        S, T, W, U : Interface "LT UNI IShape";
        E, UE : Interface "LT UNI IExt";

    procedure Setup(var Observer: Codeunit "Probe Observer")
    begin
        Obs := Observer;
        S := A;
        T := Bb;
        W := A2;
        E := C;
        Clear(U);
        Clear(UE);
    end;

    procedure Cell(Which: Text)
    var
        R: Boolean;
    begin
        ClearLastError();
        if TryIn(Which, R) then
            Obs.Observe(Which, Format(R, 0, 9))
        else
            Obs.ObserveError(Which);
    end;

    [TryFunction]
    local procedure TryIn(Which: Text; var R: Boolean)
    begin
        case Which of
            'one':
                R := S in [T];
            'selfOne':
                R := S in [S];
            'two':
                R := S in [T, W];
            'selfFirst':
                R := S in [S, T];
            'selfSecond':
                R := S in [T, S];
            'five':
                R := S in [T, W, T, W, T];
            'fiveSelfFirst':
                R := S in [S, T, W, T, W];
            'leftUnset':
                R := U in [T, W];
            'leftUnsetOne':
                R := U in [U];
            'firstUnset':
                R := S in [U, T];
            'lastUnset':
                R := S in [T, U];
            'selfThenUnset':
                R := S in [S, U];
            'fiveMiddleUnset':
                R := S in [T, W, U, W, T];
            'fiveLastUnset':
                R := S in [T, W, T, W, U];
            'extRight':
                R := S in [E];
            'extInSet':
                R := S in [T, E];
            'extSelf':
                R := E in [E, E];
            'extUnsetRight':
                R := S in [UE];
            'range':
                R := S in [T, W, S];
        end;
    end;
}

codeunit 81723 "LT UNI List"
{
    var
        Obs: Codeunit "Probe Observer";
        A: Codeunit "LT UNI A";
        Bb: Codeunit "LT UNI B";
        S, N, U : Interface "LT UNI IShape";

    procedure Setup(var Observer: Codeunit "Probe Observer")
    begin
        Obs := Observer;
        S := A;
        N := Bb;
        Clear(U);
    end;

    procedure Cell(Which: Text)
    var
        L: List of [Interface "LT UNI IShape"];
        R: Text;
    begin
        L.Add(S);
        ClearLastError();
        if TryList(Which, L, R) then
            Obs.Observe(Which, R)
        else
            Obs.ObserveError(Which);
        Obs.Observe(Which + '.count', Format(L.Count()));
    end;

    procedure EmptyList()
    var
        L: List of [Interface "LT UNI IShape"];
        R: Text;
    begin
        ClearLastError();
        if TryList('stmtRemove.in', L, R) then
            Obs.Observe('emptyStmtRemove|text', R)
        else
            Obs.Observe('emptyStmtRemove|text', GetLastErrorText());
        ClearLastError();
        if TryList('lastIndexOf.in', L, R) then
            Obs.Observe('empty.lastIndexOf', R)
        else
            Obs.ObserveError('empty.lastIndexOf');
        if TryList('parenContains.in', L, R) then
            Obs.Observe('empty.contains', R)
        else
            Obs.ObserveError('empty.contains');
    end;

    [TryFunction]
    local procedure TryList(Which: Text; var L: List of [Interface "LT UNI IShape"]; var R: Text)
    begin
        case Which of
            'parenContains.unset':
                R := Format(L.Contains((U)), 0, 9);
            'parenContains.in':
                R := Format(L.Contains((S)), 0, 9);
            'parenContains.out':
                R := Format(L.Contains((N)), 0, 9);
            'parenIndexOf.unset':
                R := Format(L.IndexOf((U)));
            'parenIndexOf.in':
                R := Format(L.IndexOf((S)));
            'doubleParenContains.unset':
                R := Format(L.Contains(((U))), 0, 9);
            'parenIfRemove.unset':
                if L.Remove((U)) then
                    R := 'true'
                else
                    R := 'false';
            'parenIfRemove.in':
                if L.Remove((S)) then
                    R := 'true'
                else
                    R := 'false';
            'parenIfRemove.out':
                if L.Remove((N)) then
                    R := 'true'
                else
                    R := 'false';
            'parenAddRange.unset':
                L.AddRange(N, (U));
            'parenAddRange.assigned':
                L.AddRange(N, (S));
            'parenAdd.unset':
                L.Add((U));
            'stmtRemove.unset':
                L.Remove(U);
            'stmtRemove.in':
                L.Remove(S);
            'stmtRemove.out':
                L.Remove(N);
            'stmtParenRemove.unset':
                L.Remove((U));
            'lastIndexOf.unset':
                R := Format(L.LastIndexOf(U));
            'lastIndexOf.in':
                R := Format(L.LastIndexOf(S));
            'lastIndexOf.out':
                R := Format(L.LastIndexOf(N));
        end;
    end;
}

codeunit 81724 "LT UNI Raise"
{
    var
        Obs: Codeunit "Probe Observer";
        Pub: Codeunit "LT UNI Events";
        A: Codeunit "LT UNI A";
        S, U : Interface "LT UNI IShape";

    procedure Setup(var Observer: Codeunit "Probe Observer")
    begin
        Obs := Observer;
        S := A;
        Clear(U);
    end;

    procedure Cell(Which: Text)
    var
        Ran: Boolean;
        Info: Text;
    begin
        ClearLastError();
        if TryRaise(Which, Ran, Info) then
            Obs.Observe(Which, Info)
        else
            Obs.ObserveError(Which);
        Obs.Observe(Which + '.ran', Format(Ran, 0, 9));
    end;

    [TryFunction]
    local procedure TryRaise(Which: Text; var Ran: Boolean; var Info: Text)
    begin
        case Which of
            'none.unset':
                Pub.OnVariantNone(U, Ran);
            'none.assigned':
                Pub.OnVariantNone(S, Ran);
            'omit.unset':
                Pub.OnVariantOmit(U, Ran);
            'omit.assigned':
                Pub.OnVariantOmit(S, Ran);
            'unused.unset':
                Pub.OnVariantUnused(U, Ran);
            'unused.assigned':
                Pub.OnVariantUnused(S, Ran);
            'read.unset':
                Pub.OnVariantRead(U, Ran, Info);
            'read.assigned':
                Pub.OnVariantRead(S, Ran, Info);
            'itfOmit.unset':
                Pub.OnInterfaceOmitted(U, Ran);
            'itfOmit.assigned':
                Pub.OnInterfaceOmitted(S, Ran);
        end;
    end;
}

codeunit 81725 "LT UNI Texts"
{
    var
        Obs: Codeunit "Probe Observer";
        A: Codeunit "LT UNI A";
        Bb: Codeunit "LT UNI B";
        S: Interface "LT UNI IShape";

    procedure Setup(var Observer: Codeunit "Probe Observer")
    begin
        Obs := Observer;
        S := A;
    end;

    procedure Cell(Which: Text)
    var
        R: Text;
    begin
        ClearLastError();
        if TryText(Which, R) then
            Obs.Observe(Which, R)
        else
            Obs.ObserveError(Which);
    end;

    [TryFunction]
    local procedure TryText(Which: Text; var R: Text)
    var
        V, VC : Variant;
        W: Dialog;
        Row: Record "LT UNI Row";
        RecRef: RecordRef;
        FRef: FieldRef;
    begin
        V := S;
        VC := Bb;
        RecRef.Open(Database::"LT UNI Row");
        case Which of
            'error.itf':
                Error('[%1]', S);
            'error.variant':
                Error('[%1]', V);
            'error.cu':
                Error('[%1]', Bb);
            'subst.itf':
                R := StrSubstNo('[%1]', S);
            'subst.variant':
                R := StrSubstNo('[%1]', V);
            'subst.variantCu':
                R := StrSubstNo('[%1]', VC);
            'subst.cu':
                R := StrSubstNo('[%1]', Bb);
            'dialogOpen.variant':
                begin
                    W.Open('#1##########', V);
                    W.Close();
                    R := 'ok';
                end;
            'dialogUpdate.variant':
                begin
                    W.Open('#1##########');
                    W.Update(1, V);
                    W.Close();
                    R := 'ok';
                end;
            'dialogUpdate.itf':
                begin
                    W.Open('#1##########');
                    W.Update(1, S);
                    W.Close();
                    R := 'ok';
                end;
            'fieldRefText.variant':
                begin
                    FRef := RecRef.Field(2);
                    FRef.Value := V;
                    R := Format(FRef.Value);
                end;
            'fieldRefCode.variant':
                begin
                    FRef := RecRef.Field(3);
                    FRef.Value := V;
                    R := Format(FRef.Value);
                end;
            'fieldRefGuid.variant':
                begin
                    FRef := RecRef.Field(4);
                    FRef.Value := V;
                    R := Format(FRef.Value);
                end;
            'fieldRefInt.variant':
                begin
                    FRef := RecRef.Field(5);
                    FRef.Value := V;
                    R := Format(FRef.Value);
                end;
            'fieldRefText.itf':
                begin
                    FRef := RecRef.Field(2);
                    FRef.Value := S;
                    R := Format(FRef.Value);
                end;
            'fieldRefSetRangeText.variant':
                begin
                    FRef := RecRef.Field(2);
                    FRef.SetRange(V);
                    R := FRef.GetFilter();
                end;
            'fieldRefSetFilterText.variant':
                begin
                    FRef := RecRef.Field(2);
                    FRef.SetFilter('%1', V);
                    R := FRef.GetFilter();
                end;
            'fieldRefSetRangeInt.variant':
                begin
                    FRef := RecRef.Field(5);
                    FRef.SetRange(V);
                    R := FRef.GetFilter();
                end;
            'recSetRangeText.variant':
                begin
                    Row.SetRange(T, V);
                    R := Row.GetFilter(T);
                end;
            'recSetFilterText.variant':
                begin
                    Row.SetFilter(T, '%1', V);
                    R := Row.GetFilter(T);
                end;
            'recSetRangeInt.variant':
                begin
                    Row.SetRange(I, V);
                    R := Row.GetFilter(I);
                end;
        end;
    end;
}
