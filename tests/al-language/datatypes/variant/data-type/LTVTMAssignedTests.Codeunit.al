// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LTVTMObjects.al (table 96950, codeunits 96950-96953)
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts (al-runner issue 12399): a Variant ASSIGNED from a temporary record variable is different from one that holds a
//   result: passed by value or moved it does not show the rows written into it. A result shares its table even when the
//   table is empty or never used. A temporary record variable passed to a Variant parameter shares its table.
// BC versions: 27 - 29

codeunit 96111 "LT VTM Assigned Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        O: Codeunit "LT VTM Obs";
        B: Codeunit "LT VTM Builder";
        E: Codeunit "LT VTM Events";
        Glob: Record "LT VTM Row" temporary;

    local procedure InsVar(var V: Variant; NewId: Integer)
    var
        R: RecordRef;
    begin
        R.GetTable(V);
        R.Init();
        R.Field(1).Value := NewId;
        R.Insert();
    end;

    local procedure CountVar(var V: Variant): Text
    var
        R: RecordRef;
    begin
        R.GetTable(V);
        exit(Format(R.Count()));
    end;

    local procedure Seed(var Tmp: Record "LT VTM Row" temporary)
    begin
        Tmp.Id := 1;
        Tmp.Insert();
    end;

    // ---- A Variant assigned from a temporary record variable ----

    [Test]
    procedure AssignedRecordByValueAndByVarSeeDifferentRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('by_value_insert', ByValueInsert());
        Observer.Observe('var_insert', VarInsert());
        Observer.Observe('recordref_in_place', RefInsertHere());
        Observer.Observe('var_parameter_hands_back', VarParameterHandsBack());
        Observer.Expect('by_value_insert', 'V=0 tmp=1');
        Observer.Expect('var_insert', 'V=0 var=1');
        Observer.Expect('recordref_in_place', 'R=1 V=0');
        Observer.Expect('var_parameter_hands_back', 'V=0');
        Observer.Verify();
    end;

    local procedure ByValueInsert(): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
    begin
        Seed(Tmp);
        V := Tmp;
        O.Ins(V, 5);
        exit('V=' + O.N(V) + ' tmp=' + Format(Tmp.Count()));
    end;

    local procedure VarInsert(): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
    begin
        Seed(Tmp);
        V := Tmp;
        InsVar(V, 5);
        exit('V=' + O.N(V) + ' var=' + CountVar(V));
    end;

    local procedure RefInsertHere(): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        R: RecordRef;
        N: Integer;
    begin
        Seed(Tmp);
        V := Tmp;
        R.GetTable(V);
        R.Field(1).Value := 5;
        R.Insert();
        N := R.Count();
        exit('R=' + Format(N) + ' V=' + O.N(V));
    end;

    local procedure VarParameterHandsBack(): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
    begin
        Seed(Tmp);
        V := Tmp;
        HandBack(V);
        exit('V=' + O.N(V));
    end;

    local procedure HandBack(var V: Variant)
    var
        L: Variant;
    begin
        L := V;
        InsVar(L, 3);
    end;

    [Test]
    procedure MovedAssignedRecordByValueSeesNoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('move_then_by_value_insert', MoveThenInsert(1));
        Observer.Observe('move_then_var_insert', MoveThenInsert(2));
        Observer.Observe('move_then_record_parameter', MoveThenInsert(3));
        Observer.Observe('var_insert_then_move', VarInsertThenMove());
        Observer.Observe('read_then_move', ReadThenMove());
        Observer.Expect('move_then_by_value_insert', 'W=0 V=0');
        Observer.Expect('move_then_var_insert', 'W=0 V=0');
        Observer.Expect('move_then_record_parameter', 'W=0 V=0');
        Observer.Expect('var_insert_then_move', 'W=0 ins(W=0,V=0)');
        Observer.Expect('read_then_move', 'C=0 W=0 V=0');
        Observer.Verify();
    end;

    local procedure MoveThenInsert(How: Integer): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        W: Variant;
    begin
        Seed(Tmp);
        V := Tmp;
        W := V;
        case How of
            1:
                O.Ins(W, 5);
            2:
                InsVar(W, 5);
            3:
                InsRec(W, 5);
        end;
        exit('W=' + O.N(W) + ' V=' + O.N(V));
    end;

    local procedure InsRec(var Rec: Record "LT VTM Row" temporary; NewId: Integer)
    begin
        Rec.Id := NewId;
        Rec.Insert();
    end;

    local procedure VarInsertThenMove() T: Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        W: Variant;
    begin
        Seed(Tmp);
        V := Tmp;
        InsVar(V, 5);
        W := V;
        T := 'W=' + O.N(W);
        O.Ins(W, 6);
        T += ' ins(W=' + O.N(W) + ',V=' + O.N(V) + ')';
    end;

    local procedure ReadThenMove(): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        W: Variant;
        C: Text;
    begin
        Seed(Tmp);
        V := Tmp;
        C := CountVar(V);
        W := V;
        O.Ins(W, 5);
        exit('C=' + C + ' W=' + O.N(W) + ' V=' + O.N(V));
    end;

    [Test]
    procedure MovedAssignedRecordHasItsOwnTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('inserted_then_moved', InsertedThenMoved());
        Observer.Observe('moved_then_inserted', MovedThenInserted());
        Observer.Observe('filtered_then_moved', FilteredThenMoved());
        Observer.Expect('inserted_then_moved', 'V=1 W=0');
        Observer.Expect('moved_then_inserted', 'V=1 W=0 then V=1 W=2');
        Observer.Expect('filtered_then_moved', 'V[n=0 t=Yes pos=1 view=VERSION(1) SORTING(Field1) WHERE(Field1=1(1..9))] W[n=0 t=Yes pos=1 view=VERSION(1) SORTING(Field1) WHERE(Field1=1(1..9))]');
        Observer.Verify();
    end;

    local procedure InsertedThenMoved(): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        W: Variant;
    begin
        Seed(Tmp);
        V := Tmp;
        InsVar(V, 5);
        W := V;
        exit('V=' + CountVar(V) + ' W=' + CountVar(W));
    end;

    local procedure MovedThenInserted() T: Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        W: Variant;
    begin
        Seed(Tmp);
        V := Tmp;
        W := V;
        InsVar(V, 5);
        T := 'V=' + CountVar(V) + ' W=' + CountVar(W);
        InsVar(W, 6);
        InsVar(W, 7);
        T += ' then V=' + CountVar(V) + ' W=' + CountVar(W);
    end;

    local procedure FilteredThenMoved(): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        W: Variant;
    begin
        Seed(Tmp);
        Tmp.SetRange(Id, 1, 9);
        V := Tmp;
        InsVar(V, 5);
        W := V;
        exit('V[' + O.One(V) + '] W[' + O.One(W) + ']');
    end;

    [Test]
    procedure AssignedRecordAsResultArrayElementAndEventArgument()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := Assigned();
        Observer.Observe('exit_of_assigned', 'V=' + CountVar(V) + ' byval=' + O.N(V));
        Observer.Observe('array_by_value', InArray());
        Observer.Observe('event_by_value', EventFromAssigned());
        Observer.Expect('exit_of_assigned', 'V=0 byval=0');
        Observer.Expect('array_by_value', 'A=1 callee=0 copy=0');
        Observer.Expect('event_by_value', 'sub=0 ins=0 V=1');
        Observer.Verify();
    end;

    local procedure Assigned(): Variant
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
    begin
        Seed(Tmp);
        V := Tmp;
        InsVar(V, 5);
        exit(V);
    end;

    local procedure InArray(): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        A: array[2] of Variant;
        A2: array[2] of Variant;
    begin
        A[1] := Tmp;
        InsVar(A[1], 5);
        CopyArray(A2, A, 1);
        exit('A=' + CountVar(A[1]) + ' callee=' + ArrVar(A) + ' copy=' + CountVar(A2[1]));
    end;

    local procedure ArrVar(P: array[2] of Variant): Text
    begin
        exit(CountVar(P[1]));
    end;

    local procedure EventFromAssigned() T: Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
    begin
        V := Tmp;
        InsVar(V, 5);
        E.OnByValue(V, T);
        T += ' V=' + CountVar(V);
    end;

    // ---- Writing through a record parameter, or a later result, gives a shared table ----

    [Test]
    procedure AssignedRecordThenRecordParameterOrResult()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('record_parameter_first', AsRecordThenVariantParameter());
        Observer.Observe('result_assigned_over_it', ResultOverAssigned());
        Observer.Expect('record_parameter_first', 'here=1 passed=1 V=1');
        Observer.Expect('result_assigned_over_it', 'W=3 X=3 byval=3');
        Observer.Verify();
    end;

    local procedure AsRecordThenVariantParameter(): Text
    var
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        T: Text;
    begin
        V := Tmp;
        T := PassRec(V);
        exit(T + ' V=' + CountVar(V));
    end;

    local procedure PassRec(var Rec: Record "LT VTM Row" temporary): Text
    begin
        Rec.Id := 7;
        Rec.Insert();
        exit('here=' + Format(Rec.Count()) + ' passed=' + O.N(Rec));
    end;

    local procedure ResultOverAssigned(): Text
    var
        V: Variant;
        W: Variant;
        X: Variant;
        Tmp: Record "LT VTM Row" temporary;
    begin
        V := Tmp;
        V := B.Build(3);
        W := V;
        X := W;
        exit('W=' + CountVar(W) + ' X=' + CountVar(X) + ' byval=' + O.N(X));
    end;

    // ---- A result shares its table even when the table is empty or never used ----

    [Test]
    procedure ResultOfAnEmptyTemporaryRecordSharesTheTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('never_used', MoveResult(NeverUsed()));
        Observer.Observe('emptied', MoveResult(Emptied()));
        Observer.Observe('only_read', MoveResult(OnlyRead()));
        Observer.Observe('load_fields', LoadFieldsMoved());
        Observer.Observe('array_never_used', ArrayNeverUsed());
        Observer.Expect('never_used', 'W=2 V=2');
        Observer.Expect('emptied', 'W=2 V=2');
        Observer.Expect('only_read', 'W=2 V=2');
        Observer.Expect('load_fields', 'W=2 V=2');
        Observer.Expect('array_never_used', 'A2=1 A=1');
        Observer.Verify();
    end;

    local procedure MoveResult(V: Variant): Text
    var
        W: Variant;
    begin
        W := V;
        O.Ins(W, 5);
        InsVar(W, 6);
        exit('W=' + O.N(W) + ' V=' + O.N(V));
    end;

    local procedure NeverUsed(): Variant
    var
        Tmp: Record "LT VTM Row" temporary;
    begin
        exit(Tmp);
    end;

    local procedure Emptied(): Variant
    var
        Tmp: Record "LT VTM Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.DeleteAll();
        exit(Tmp);
    end;

    local procedure OnlyRead(): Variant
    var
        Tmp: Record "LT VTM Row" temporary;
    begin
        if Tmp.IsEmpty() then;
        exit(Tmp);
    end;

    local procedure LoadFields(): Variant
    var
        Tmp: Record "LT VTM Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.SetLoadFields(Amount);
        exit(Tmp);
    end;

    local procedure LoadFieldsMoved(): Text
    var
        V: Variant;
        W: Variant;
    begin
        V := LoadFields();
        W := V;
        O.Ins(W, 5);
        exit('W=' + O.N(W) + ' V=' + O.N(V));
    end;

    local procedure ArrayNeverUsed(): Text
    var
        A: array[2] of Variant;
        A2: array[2] of Variant;
    begin
        A[1] := NeverUsed();
        CopyArray(A2, A, 1);
        InsVar(A2[1], 5);
        exit('A2=' + O.N(A2[1]) + ' A=' + O.N(A[1]));
    end;

    [Test]
    procedure ResultOfAGlobalAndAnEmptyRecordArgumentShareTheTable()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        T: Text;
    begin
        V := GlobResult();
        InsVar(V, 5);
        Observer.Observe('global_never_used', 'V=' + O.N(V) + ' glob=' + Format(Glob.Count()));
        T := CalleeInserts(Tmp);
        Observer.Observe('empty_record_argument', T + ' tmp=' + Format(Tmp.Count()));
        Observer.Expect('global_never_used', 'V=1 glob=1');
        Observer.Expect('empty_record_argument', 'P=1 tmp=1');
        Observer.Verify();
    end;

    local procedure GlobResult(): Variant
    begin
        exit(Glob);
    end;

    local procedure CalleeInserts(P: Variant): Text
    begin
        InsVar(P, 3);
        exit('P=' + O.N(P));
    end;

    [Test]
    procedure ByValueEventParameterSharesTheTable()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT VTM Row" temporary;
        V: Variant;
        T: Text;
        U: Text;
    begin
        V := B.Build(3);
        E.OnByValue(V, T);
        Observer.Observe('from_result', T + ' V=' + O.N(V));
        Seed(Tmp);
        E.OnByValue(Tmp, U);
        Observer.Observe('from_record_variable', U + ' tmp=' + Format(Tmp.Count()));
        Observer.Expect('from_result', 'sub=3 ins=4 V=4');
        Observer.Expect('from_record_variable', 'sub=1 ins=2 tmp=2');
        Observer.Verify();
    end;
}
