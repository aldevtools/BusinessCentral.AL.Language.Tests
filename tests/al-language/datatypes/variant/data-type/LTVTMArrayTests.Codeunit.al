// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LTVTMObjects.al (table 96950, codeunits 96950 and 96951)
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts (al-runner issue 12399): an array of Variant passed by value, by var or through CopyArray holds the same temporary
//   table as the caller's element; a filter the callee sets stays in the callee. An element that got its record from a
//   record variable is different, see codeunit 96111.
// BC versions: 27 - 29

interface "LT VTM Arr Src"
{
    procedure Take(P: array[2] of Variant): Text;
}

codeunit 96958 "LT VTM Arr Callee" implements "LT VTM Arr Src"
{
    var
        O: Codeunit "LT VTM Obs";

    procedure Take(P: array[2] of Variant): Text
    begin
        O.Ins(P[1], 11);
        exit('in[' + O.One(P[1]) + ']');
    end;
}

codeunit 96959 "LT VTM Arr Holder"
{
    var
        B: Codeunit "LT VTM Builder";
        O: Codeunit "LT VTM Obs";
        GA: array[2] of Variant;

    local procedure ByValue(P: array[2] of Variant): Text
    var
        T: Text;
    begin
        T := 'in[' + O.One(P[1]) + ']';
        O.Ins(P[1], 11);
        exit(T + ' ins=' + O.N(P[1]));
    end;

    local procedure ByVar(var P: array[2] of Variant): Text
    begin
        O.Ins(P[1], 11);
        exit('in[' + O.One(P[1]) + ']');
    end;

    local procedure Hop(P: array[2] of Variant): Text
    begin
        exit(ByValue(P));
    end;

    local procedure Narrow(P: array[2] of Variant): Text
    begin
        NarrowRec(P[1]);
        exit('in[' + O.One(P[1]) + ']');
    end;

    local procedure NarrowRec(var R: Record "LT VTM Row" temporary)
    begin
        R.SetRange(Id, 1);
    end;

    local procedure Empty(P: array[2] of Variant): Text
    var
        R: RecordRef;
    begin
        R.GetTable(P[1]);
        R.Reset();
        R.DeleteAll();
        Clear(P);
        exit('emptied');
    end;

    local procedure IntoLocal(P: array[2] of Variant): Text
    var
        V: Variant;
    begin
        V := P[1];
        O.Ins(V, 12);
        exit('in[' + O.One(V) + '] P=' + O.N(P[1]));
    end;

    procedure Move(C: Integer) T: Text
    var
        A: array[2] of Variant;
        A2: array[2] of Variant;
        Tmp: Record "LT VTM Row" temporary;
        Callee: Codeunit "LT VTM Arr Callee";
        S: Interface "LT VTM Arr Src";
    begin
        A[1] := B.Build(3);
        case C of
            1:
                T := ByValue(A) + ' caller[' + O.One(A[1]) + ']';
            2:
                T := ByVar(A) + ' caller[' + O.One(A[1]) + ']';
            3:
                T := Hop(A) + ' caller[' + O.One(A[1]) + ']';
            4:
                T := Narrow(A) + ' caller[' + O.One(A[1]) + ']';
            5:
                T := Empty(A) + ' caller[' + O.One(A[1]) + ']';
            6:
                T := IntoLocal(A) + ' caller[' + O.One(A[1]) + ']';
            7:
                T := Callee.Take(A) + ' caller[' + O.One(A[1]) + ']';
            8:
                begin
                    S := Callee;
                    T := S.Take(A) + ' caller[' + O.One(A[1]) + ']';
                end;
            9:
                begin
                    GA[1] := B.Build(3);
                    T := ByValue(GA) + ' caller[' + O.One(GA[1]) + ']';
                end;
            10:
                begin
                    // The element gets its record from a record variable.
                    Tmp.Id := 1;
                    Tmp.Insert();
                    A[1] := Tmp;
                    T := 'before=' + O.N(A[1]);
                    O.Ins(A[1], 5);
                    T += ' ' + ByValue(A) + ' caller[' + O.One(A[1]) + '] tmp=' + Format(Tmp.Count());
                end;
            11:
                begin
                    CopyArray(A2, A, 1);
                    T := O.Two(A2[1], A[1]);
                end;
            12:
                begin
                    A[1] := B.BuildState();
                    T := ByValue(A) + ' caller[' + O.One(A[1]) + ']';
                end;
            13:
                begin
                    A[1] := B.BuildTempType();
                    T := ByValue(A) + ' caller[' + O.One(A[1]) + ']';
                end;
        end;
    end;
}

codeunit 96110 "LT VTM Array Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H: Codeunit "LT VTM Arr Holder";
        B: Codeunit "LT VTM Builder";
        O: Codeunit "LT VTM Obs";

    local procedure StdView(): Text
    begin
        exit('VERSION(1) SORTING(Field1) WHERE(Field1=1(1..99))');
    end;

    local procedure Std(): Text
    begin
        exit('n=3 t=Yes pos=2 view=' + StdView());
    end;

    // Four rows seen by callee and caller after the callee inserted one.
    local procedure Four(): Text
    begin
        exit('n=4 t=Yes pos=2 view=' + StdView());
    end;

    [Test]
    procedure ByValueArrayElementSharesTheTable()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2] of Variant;
    begin
        Observer.Observe('by_value', H.Move(1));
        Observer.Observe('two_hops', H.Move(3));
        Observer.Observe('global_array', H.Move(9));
        A[1] := B.Build(3);
        Observer.Observe('in_test_codeunit', Take(A) + ' caller[' + O.One(A[1]) + ']');
        Observer.Expect('by_value', 'in[' + Std() + '] ins=4 caller[' + Four() + ']');
        Observer.Expect('two_hops', 'in[' + Std() + '] ins=4 caller[' + Four() + ']');
        Observer.Expect('global_array', 'in[' + Std() + '] ins=4 caller[' + Four() + ']');
        Observer.Expect('in_test_codeunit', 'in[' + Four() + '] caller[' + Four() + ']');
        Observer.Verify();
    end;

    local procedure Take(P: array[2] of Variant): Text
    begin
        O.Ins(P[1], 11);
        exit('in[' + O.One(P[1]) + ']');
    end;

    [Test]
    procedure VarArrayAndOtherObjectShareTheTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('var_array', H.Move(2));
        Observer.Observe('other_codeunit', H.Move(7));
        Observer.Observe('interface', H.Move(8));
        Observer.Expect('var_array', 'in[' + Four() + '] caller[' + Four() + ']');
        Observer.Expect('other_codeunit', 'in[' + Four() + '] caller[' + Four() + ']');
        Observer.Expect('interface', 'in[' + Four() + '] caller[' + Four() + ']');
        Observer.Verify();
    end;

    [Test]
    procedure FilterSetByTheCalleeStaysInTheCallee()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('filtered', H.Move(4));
        Observer.Expect('filtered', 'in[n=1 t=Yes pos=2 view=VERSION(1) SORTING(Field1) WHERE(Field1=1(1))] caller[' + Std() + ']');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAllByTheCalleeEmptiesTheCaller()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('emptied', H.Move(5));
        Observer.Expect('emptied', 'emptied caller[n=0 t=Yes pos=2 view=' + StdView() + ']');
        Observer.Verify();
    end;

    [Test]
    procedure ElementIntoLocalVariantAndCopyArrayShareTheTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('into_local', H.Move(6));
        Observer.Observe('copyarray', H.Move(11));
        Observer.Expect('into_local', 'in[' + Four() + '] P=4 caller[' + Four() + ']');
        Observer.Expect('copyarray', 'new[' + Std() + '] old[' + Std() + '] insNew(old=4,new=4) insOld(new=5,old=5) clrOld(new=5)');
        Observer.Verify();
    end;

    [Test]
    procedure ElementFromARecordVariableByValueSeesNoRows()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
    begin
        Seen := 'n=0 t=Yes pos=1 view=VERSION(1) SORTING(Field1)';
        Observer.Observe('record_variable', H.Move(10));
        Observer.Expect('record_variable', 'before=0 in[' + Seen + '] ins=0 caller[' + Seen + '] tmp=1');
        Observer.Verify();
    end;

    [Test]
    procedure RecordStateAndTableTypeTemporaryThroughAByValueArray()
    var
        Observer: Codeunit "Probe Observer";
        State: Text;
        Temp: Text;
    begin
        State := 'n=2 t=Yes pos=3 view=VERSION(1) SORTING(Field2) ORDER(1)';
        Temp := 'n=2 t=Yes pos=2 view=VERSION(1) SORTING(Field1)';
        Observer.Observe('state', H.Move(12));
        Observer.Observe('tabletype', H.Move(13));
        Observer.Expect('state', 'in[' + State + '] ins=2 caller[' + State + ']');
        Observer.Expect('tabletype', 'in[' + Temp + '] ins=3 caller[n=3 t=Yes pos=2 view=VERSION(1) SORTING(Field1)]');
        Observer.Verify();
    end;
}
