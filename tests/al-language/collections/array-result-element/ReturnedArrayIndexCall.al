// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copyarray-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; own codeunits 86005, 86006, 86008 and 86009
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642 (an element of the array a procedure returns, P.GetInts()[2]). ReturnedArrayElement.al
//   measured an index that is a literal, a variable or an Integer expression, a call that changes the global array (Bump) for exit(Global) and for
//   a named result built with CopyArray, and results of one and two dimensions. This file measures what is left:
//   - an index that calls a procedure, for every form of the returned array: exit(Global) (GetInts), a named result filled by CopyArray (GetNamed),
//     exit(Global) inside a procedure that has a named result (GetNamedExit), a var parameter returned as it is (EchoVar), a var parameter copied into
//     a named result (EchoVarNamed) and a by-value parameter returned (EchoVal); Integer, and Guid for the first, second and fourth form;
//   - the index call changes one element, clears the whole array, assigns the whole array (CopyArray), returns a global variable, assigns a global
//     and returns it, or is itself an element of a returned array;
//   - a returned array of three dimensions and of ten dimensions: one element, a row, indexes of zero and past the end in every dimension and
//     in the middle one, and the element types Integer, Guid, Text[10], Decimal, Boolean and Date for three dimensions.
//   Every cell records the value read, the log of the procedures that ran (G exit(Global) form, N named copy, X exit(Global) in a named result, E
//   echo of a parameter, B element change, C clear, A assign, V returns the global, S assigns the global and returns it, I element of a returned
//   array) and the state of the provider's array and of the caller's array afterwards.
//   Round 5 of the review (HIGH 2) added the second half: the way the result is built, with an index call that changes the source array by one
//   element (Bump) or by CopyArray over the whole array (Whole), for an Integer array and a Guid array (codeunits 86008 and 86009): exit(Global), exit of
//   a global inside a procedure with a named result, a result forwarded by exit(Call()) one and two levels, exit(EchoVar(Global)), exit of a var parameter,
//   a named result filled element by element, by CopyArray, a local array, exit of a by-value parameter and exit(EchoVal(Global)); and a var parameter
//   that received a shorter array (read in range and past the passed length). Result: exit of an array variable of a global or a var parameter, or of a
//   result that is itself exited from one, is the live array; a named result, a local array and a by-value parameter are copies made before the exit.
//   Plain assignment of an array (R := Global, Global := Other, L := Global, Target := P.GetInts()) does not compile (AL0145): must-not-compile cases 2641,
//   4019 and 4023, so the copy-on-assignment cell cannot exist.
// Result: see the assertions (measured on BC 27.5, 28.5 and 29.0 locally; the pull request CI run confirms them).
// BC versions: 27.5, 28.5, 29.0

// local object: the receiver of the index cells: one procedure per form of a returned array and per kind of index call
codeunit 86005 "COL RetArr Idx Provider"
{
    var
        Ints: array[3] of Integer;
        Other: array[3] of Integer;
        IdxList: array[2] of Integer;
        Guids: array[2] of Guid;
        OtherGuids: array[2] of Guid;
        Idx: Integer;
        Log: Text;

    procedure Seed()
    begin
        Ints[1] := 10;
        Ints[2] := 20;
        Ints[3] := 30;
        Other[1] := 1;
        Other[2] := 2;
        Other[3] := 3;
        IdxList[1] := 1;
        IdxList[2] := 2;
        Evaluate(Guids[1], '{11111111-1111-1111-1111-111111111111}');
        Evaluate(Guids[2], '{22222222-2222-2222-2222-222222222222}');
        Evaluate(OtherGuids[1], '{aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa}');
        Evaluate(OtherGuids[2], '{bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb}');
        Idx := 2;
        Log := '';
    end;

    procedure FillArr(var A: array[3] of Integer)
    begin
        A[1] := 10;
        A[2] := 20;
        A[3] := 30;
    end;

    procedure FillGuidArr(var A: array[2] of Guid)
    begin
        Evaluate(A[1], '{11111111-1111-1111-1111-111111111111}');
        Evaluate(A[2], '{22222222-2222-2222-2222-222222222222}');
    end;

    procedure Dump(): Text
    begin
        exit(Format(Ints[1]) + ',' + Format(Ints[2]) + ',' + Format(Ints[3]) + ' idx=' + Format(Idx));
    end;

    procedure DumpGuids(): Text
    begin
        exit(Format(Guids[1]) + ',' + Format(Guids[2]));
    end;

    procedure TakeLog() Result: Text
    begin
        Result := Log;
        Log := '';
    end;

    // The forms of a returned Integer array
    procedure GetInts(): array[3] of Integer
    begin
        Log += 'G';
        exit(Ints);
    end;

    procedure GetNamed() R: array[3] of Integer
    begin
        Log += 'N';
        CopyArray(R, Ints, 1);
    end;

    procedure GetNamedExit() R: array[3] of Integer
    begin
        Log += 'X';
        exit(Ints);
    end;

    procedure EchoVar(var A: array[3] of Integer): array[3] of Integer
    begin
        Log += 'E';
        exit(A);
    end;

    procedure EchoVarNamed(var A: array[3] of Integer) R: array[3] of Integer
    begin
        Log += 'E';
        CopyArray(R, A, 1);
    end;

    procedure EchoVal(A: array[3] of Integer): array[3] of Integer
    begin
        Log += 'E';
        exit(A);
    end;

    // The forms of a returned Guid array
    procedure GetGuids(): array[2] of Guid
    begin
        Log += 'G';
        exit(Guids);
    end;

    procedure GetNamedGuids() R: array[2] of Guid
    begin
        Log += 'N';
        CopyArray(R, Guids, 1);
    end;

    procedure EchoVarGuids(var A: array[2] of Guid): array[2] of Guid
    begin
        Log += 'E';
        exit(A);
    end;

    // The index calls on the provider's global array
    procedure Bump(): Integer
    begin
        Log += 'B';
        Ints[2] := 99;
        exit(2);
    end;

    procedure ClearAll(): Integer
    begin
        Log += 'C';
        Clear(Ints);
        exit(2);
    end;

    procedure AssignAll(): Integer
    begin
        Log += 'A';
        CopyArray(Ints, Other, 1);
        exit(2);
    end;

    procedure ReturnsGlobal(): Integer
    begin
        Log += 'V';
        exit(Idx);
    end;

    procedure SetIdx(): Integer
    begin
        Log += 'S';
        Idx := 3;
        exit(Idx);
    end;

    procedure GetIdxs(): array[2] of Integer
    begin
        Log += 'I';
        exit(IdxList);
    end;

    procedure BumpGuid(): Integer
    begin
        Log += 'B';
        Evaluate(Guids[2], '{99999999-9999-9999-9999-999999999999}');
        exit(2);
    end;

    procedure ClearGuids(): Integer
    begin
        Log += 'C';
        Clear(Guids);
        exit(2);
    end;

    procedure AssignGuids(): Integer
    begin
        Log += 'A';
        CopyArray(Guids, OtherGuids, 1);
        exit(2);
    end;

    // The index calls on a caller's array that was passed by var
    procedure BumpArr(var A: array[3] of Integer): Integer
    begin
        Log += 'B';
        A[2] := 99;
        exit(2);
    end;

    procedure ClearArr(var A: array[3] of Integer): Integer
    begin
        Log += 'C';
        Clear(A);
        exit(2);
    end;

    procedure AssignArr(var A: array[3] of Integer): Integer
    begin
        Log += 'A';
        CopyArray(A, Other, 1);
        exit(2);
    end;

    procedure BumpGuidArr(var A: array[2] of Guid): Integer
    begin
        Log += 'B';
        Evaluate(A[2], '{99999999-9999-9999-9999-999999999999}');
        exit(2);
    end;

    procedure ClearGuidArr(var A: array[2] of Guid): Integer
    begin
        Log += 'C';
        Clear(A);
        exit(2);
    end;

    procedure AssignGuidArr(var A: array[2] of Guid): Integer
    begin
        Log += 'A';
        CopyArray(A, OtherGuids, 1);
        exit(2);
    end;
}

// local object: the receiver of the cells with three and ten dimensions
codeunit 86006 "COL RetArr Dims Provider"
{
    var
        G3: array[2, 3, 4] of Integer;
        G10: array[2, 2, 2, 2, 2, 2, 2, 2, 2, 2] of Integer;
        T3: array[2, 3, 4] of Text[10];
        D3: array[2, 3, 4] of Decimal;
        B3: array[2, 3, 4] of Boolean;
        Dt3: array[2, 3, 4] of Date;
        Gu3: array[2, 3, 4] of Guid;
        Gu10: array[2, 2, 2, 2, 2, 2, 2, 2, 2, 2] of Guid;
        Log: Text;

    procedure Seed()
    var
        I: Integer;
        J: Integer;
        K: Integer;
    begin
        for I := 1 to 2 do
            for J := 1 to 3 do
                for K := 1 to 4 do begin
                    G3[I, J, K] := I * 100 + J * 10 + K;
                    T3[I, J, K] := 't' + Format(I) + Format(J) + Format(K);
                    D3[I, J, K] := I * 100 + J * 10 + K + 0.5;
                    B3[I, J, K] := (I + J + K) mod 2 = 0;
                    Dt3[I, J, K] := DMY2Date(I, J, 2026 + K);
                    Evaluate(Gu3[I, J, K], '{' + Format(I) + Format(J) + Format(K) + '00000-0000-0000-0000-000000000000}');
                end;
        G10[1, 1, 1, 1, 1, 1, 1, 1, 1, 1] := 1;
        G10[2, 2, 2, 2, 2, 2, 2, 2, 2, 2] := 222;
        G10[1, 2, 1, 2, 1, 2, 1, 2, 1, 2] := 1212;
        Evaluate(Gu10[2, 2, 2, 2, 2, 2, 2, 2, 2, 2], '{22222222-2222-2222-2222-222222222222}');
        Log := '';
    end;

    procedure TakeLog() Result: Text
    begin
        Result := Log;
        Log := '';
    end;

    procedure Get3(): array[2, 3, 4] of Integer
    begin
        Log += 'G';
        exit(G3);
    end;

    procedure Get10(): array[2, 2, 2, 2, 2, 2, 2, 2, 2, 2] of Integer
    begin
        Log += 'G';
        exit(G10);
    end;

    procedure GetText3(): array[2, 3, 4] of Text[10]
    begin
        exit(T3);
    end;

    procedure GetDecimal3(): array[2, 3, 4] of Decimal
    begin
        exit(D3);
    end;

    procedure GetBoolean3(): array[2, 3, 4] of Boolean
    begin
        exit(B3);
    end;

    procedure GetDate3(): array[2, 3, 4] of Date
    begin
        exit(Dt3);
    end;

    procedure GetGuid3(): array[2, 3, 4] of Guid
    begin
        exit(Gu3);
    end;

    procedure GetGuid10(): array[2, 2, 2, 2, 2, 2, 2, 2, 2, 2] of Guid
    begin
        exit(Gu10);
    end;

    procedure Change3(): Integer
    begin
        Log += 'B';
        G3[2, 3, 4] := 999;
        exit(3);
    end;
}

// local object: the tests of this probe
codeunit 86007 "COL RetArr Idx Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure IndexCall_Integer_ExitGlobal()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Idx Provider";
        A: array[3] of Integer;
        V: Integer;
    begin
        P.Seed();
        P.FillArr(A);
        V := P.GetInts()[P.Bump()];
        Observer.Observe('Bump', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetInts()[P.ClearAll()];
        Observer.Observe('ClearAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetInts()[P.AssignAll()];
        Observer.Observe('AssignAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetInts()[P.ReturnsGlobal()];
        Observer.Observe('ReturnsGlobal', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetInts()[P.SetIdx()];
        Observer.Observe('SetIdx', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetInts()[P.GetIdxs()[2]];
        Observer.Observe('ElementOfReturned', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        Observer.Expect('Bump', '99|GB|10,99,30 idx=2|10,20,30');
        Observer.Expect('ClearAll', '0|GC|0,0,0 idx=2|10,20,30');
        Observer.Expect('AssignAll', '2|GA|1,2,3 idx=2|10,20,30');
        Observer.Expect('ReturnsGlobal', '20|GV|10,20,30 idx=2|10,20,30');
        Observer.Expect('SetIdx', '30|GS|10,20,30 idx=3|10,20,30');
        Observer.Expect('ElementOfReturned', '20|GI|10,20,30 idx=2|10,20,30');
        Observer.Verify();
    end;

    [Test]
    procedure IndexCall_Integer_NamedCopy()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Idx Provider";
        A: array[3] of Integer;
        V: Integer;
    begin
        P.Seed();
        P.FillArr(A);
        V := P.GetNamed()[P.Bump()];
        Observer.Observe('Bump', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamed()[P.ClearAll()];
        Observer.Observe('ClearAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamed()[P.AssignAll()];
        Observer.Observe('AssignAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamed()[P.ReturnsGlobal()];
        Observer.Observe('ReturnsGlobal', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamed()[P.SetIdx()];
        Observer.Observe('SetIdx', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamed()[P.GetIdxs()[2]];
        Observer.Observe('ElementOfReturned', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        Observer.Expect('Bump', '20|NB|10,99,30 idx=2|10,20,30');
        Observer.Expect('ClearAll', '20|NC|0,0,0 idx=2|10,20,30');
        Observer.Expect('AssignAll', '20|NA|1,2,3 idx=2|10,20,30');
        Observer.Expect('ReturnsGlobal', '20|NV|10,20,30 idx=2|10,20,30');
        Observer.Expect('SetIdx', '30|NS|10,20,30 idx=3|10,20,30');
        Observer.Expect('ElementOfReturned', '20|NI|10,20,30 idx=2|10,20,30');
        Observer.Verify();
    end;

    [Test]
    procedure IndexCall_Integer_NamedExit()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Idx Provider";
        A: array[3] of Integer;
        V: Integer;
    begin
        P.Seed();
        P.FillArr(A);
        V := P.GetNamedExit()[P.Bump()];
        Observer.Observe('Bump', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamedExit()[P.ClearAll()];
        Observer.Observe('ClearAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamedExit()[P.AssignAll()];
        Observer.Observe('AssignAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamedExit()[P.ReturnsGlobal()];
        Observer.Observe('ReturnsGlobal', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamedExit()[P.SetIdx()];
        Observer.Observe('SetIdx', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.GetNamedExit()[P.GetIdxs()[2]];
        Observer.Observe('ElementOfReturned', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        Observer.Expect('Bump', '99|XB|10,99,30 idx=2|10,20,30');
        Observer.Expect('ClearAll', '0|XC|0,0,0 idx=2|10,20,30');
        Observer.Expect('AssignAll', '2|XA|1,2,3 idx=2|10,20,30');
        Observer.Expect('ReturnsGlobal', '20|XV|10,20,30 idx=2|10,20,30');
        Observer.Expect('SetIdx', '30|XS|10,20,30 idx=3|10,20,30');
        Observer.Expect('ElementOfReturned', '20|XI|10,20,30 idx=2|10,20,30');
        Observer.Verify();
    end;

    [Test]
    procedure IndexCall_Integer_EchoVar()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Idx Provider";
        A: array[3] of Integer;
        V: Integer;
    begin
        P.Seed();
        P.FillArr(A);
        V := P.EchoVar(A)[P.BumpArr(A)];
        Observer.Observe('Bump', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVar(A)[P.ClearArr(A)];
        Observer.Observe('ClearAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVar(A)[P.AssignArr(A)];
        Observer.Observe('AssignAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVar(A)[P.ReturnsGlobal()];
        Observer.Observe('ReturnsGlobal', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVar(A)[P.SetIdx()];
        Observer.Observe('SetIdx', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVar(A)[P.GetIdxs()[2]];
        Observer.Observe('ElementOfReturned', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        Observer.Expect('Bump', '99|EB|10,20,30 idx=2|10,99,30');
        Observer.Expect('ClearAll', '0|EC|10,20,30 idx=2|0,0,0');
        Observer.Expect('AssignAll', '2|EA|10,20,30 idx=2|1,2,3');
        Observer.Expect('ReturnsGlobal', '20|EV|10,20,30 idx=2|10,20,30');
        Observer.Expect('SetIdx', '30|ES|10,20,30 idx=3|10,20,30');
        Observer.Expect('ElementOfReturned', '20|EI|10,20,30 idx=2|10,20,30');
        Observer.Verify();
    end;

    [Test]
    procedure IndexCall_Integer_EchoVarNamed()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Idx Provider";
        A: array[3] of Integer;
        V: Integer;
    begin
        P.Seed();
        P.FillArr(A);
        V := P.EchoVarNamed(A)[P.BumpArr(A)];
        Observer.Observe('Bump', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVarNamed(A)[P.ClearArr(A)];
        Observer.Observe('ClearAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVarNamed(A)[P.AssignArr(A)];
        Observer.Observe('AssignAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVarNamed(A)[P.ReturnsGlobal()];
        Observer.Observe('ReturnsGlobal', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVarNamed(A)[P.SetIdx()];
        Observer.Observe('SetIdx', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVarNamed(A)[P.GetIdxs()[2]];
        Observer.Observe('ElementOfReturned', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        Observer.Expect('Bump', '20|EB|10,20,30 idx=2|10,99,30');
        Observer.Expect('ClearAll', '20|EC|10,20,30 idx=2|0,0,0');
        Observer.Expect('AssignAll', '20|EA|10,20,30 idx=2|1,2,3');
        Observer.Expect('ReturnsGlobal', '20|EV|10,20,30 idx=2|10,20,30');
        Observer.Expect('SetIdx', '30|ES|10,20,30 idx=3|10,20,30');
        Observer.Expect('ElementOfReturned', '20|EI|10,20,30 idx=2|10,20,30');
        Observer.Verify();
    end;

    [Test]
    procedure IndexCall_Integer_EchoVal()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Idx Provider";
        A: array[3] of Integer;
        V: Integer;
    begin
        P.Seed();
        P.FillArr(A);
        V := P.EchoVal(A)[P.BumpArr(A)];
        Observer.Observe('Bump', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVal(A)[P.ClearArr(A)];
        Observer.Observe('ClearAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVal(A)[P.AssignArr(A)];
        Observer.Observe('AssignAll', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVal(A)[P.ReturnsGlobal()];
        Observer.Observe('ReturnsGlobal', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVal(A)[P.SetIdx()];
        Observer.Observe('SetIdx', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        P.Seed();
        P.FillArr(A);
        V := P.EchoVal(A)[P.GetIdxs()[2]];
        Observer.Observe('ElementOfReturned', Format(V) + '|' + P.TakeLog() + '|' + P.Dump() + '|' + Format(A[1]) + ',' + Format(A[2]) + ',' + Format(A[3]));
        Observer.Expect('Bump', '20|EB|10,20,30 idx=2|10,99,30');
        Observer.Expect('ClearAll', '20|EC|10,20,30 idx=2|0,0,0');
        Observer.Expect('AssignAll', '20|EA|10,20,30 idx=2|1,2,3');
        Observer.Expect('ReturnsGlobal', '20|EV|10,20,30 idx=2|10,20,30');
        Observer.Expect('SetIdx', '30|ES|10,20,30 idx=3|10,20,30');
        Observer.Expect('ElementOfReturned', '20|EI|10,20,30 idx=2|10,20,30');
        Observer.Verify();
    end;

    [Test]
    procedure IndexCall_Guid_ExitGlobal()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Idx Provider";
        A: array[2] of Guid;
        G: Guid;
    begin
        P.Seed();
        P.FillGuidArr(A);
        G := P.GetGuids()[P.BumpGuid()];
        Observer.Observe('Bump', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        P.Seed();
        P.FillGuidArr(A);
        G := P.GetGuids()[P.ClearGuids()];
        Observer.Observe('ClearAll', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        P.Seed();
        P.FillGuidArr(A);
        G := P.GetGuids()[P.AssignGuids()];
        Observer.Observe('AssignAll', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        P.Seed();
        P.FillGuidArr(A);
        G := P.GetGuids()[P.ReturnsGlobal()];
        Observer.Observe('ReturnsGlobal', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        Observer.Expect('Bump', '{99999999-9999-9999-9999-999999999999}|GB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('ClearAll', '{00000000-0000-0000-0000-000000000000}|GC|{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('AssignAll', '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|GA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('ReturnsGlobal', '{22222222-2222-2222-2222-222222222222}|GV|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}');
        Observer.Verify();
    end;

    [Test]
    procedure IndexCall_Guid_NamedCopy()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Idx Provider";
        A: array[2] of Guid;
        G: Guid;
    begin
        P.Seed();
        P.FillGuidArr(A);
        G := P.GetNamedGuids()[P.BumpGuid()];
        Observer.Observe('Bump', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        P.Seed();
        P.FillGuidArr(A);
        G := P.GetNamedGuids()[P.ClearGuids()];
        Observer.Observe('ClearAll', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        P.Seed();
        P.FillGuidArr(A);
        G := P.GetNamedGuids()[P.AssignGuids()];
        Observer.Observe('AssignAll', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        P.Seed();
        P.FillGuidArr(A);
        G := P.GetNamedGuids()[P.ReturnsGlobal()];
        Observer.Observe('ReturnsGlobal', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        Observer.Expect('Bump', '{22222222-2222-2222-2222-222222222222}|NB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('ClearAll', '{22222222-2222-2222-2222-222222222222}|NC|{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('AssignAll', '{22222222-2222-2222-2222-222222222222}|NA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('ReturnsGlobal', '{22222222-2222-2222-2222-222222222222}|NV|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}');
        Observer.Verify();
    end;

    [Test]
    procedure IndexCall_Guid_EchoVar()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Idx Provider";
        A: array[2] of Guid;
        G: Guid;
    begin
        P.Seed();
        P.FillGuidArr(A);
        G := P.EchoVarGuids(A)[P.BumpGuidArr(A)];
        Observer.Observe('Bump', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        P.Seed();
        P.FillGuidArr(A);
        G := P.EchoVarGuids(A)[P.ClearGuidArr(A)];
        Observer.Observe('ClearAll', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        P.Seed();
        P.FillGuidArr(A);
        G := P.EchoVarGuids(A)[P.AssignGuidArr(A)];
        Observer.Observe('AssignAll', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        P.Seed();
        P.FillGuidArr(A);
        G := P.EchoVarGuids(A)[P.ReturnsGlobal()];
        Observer.Observe('ReturnsGlobal', Format(G) + '|' + P.TakeLog() + '|' + P.DumpGuids() + '|' + Format(A[1]) + ',' + Format(A[2]));
        Observer.Expect('Bump', '{99999999-9999-9999-9999-999999999999}|EB|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('ClearAll', '{00000000-0000-0000-0000-000000000000}|EC|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{00000000-0000-0000-0000-000000000000},{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('AssignAll', '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|EA|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Expect('ReturnsGlobal', '{22222222-2222-2222-2222-222222222222}|EV|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}');
        Observer.Verify();
    end;

    [Test]
    procedure Dims3_Elements()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Dims Provider";
        Row: Integer;
    begin
        P.Seed();
        Observer.Observe('integer [2,3,4]', Format(P.Get3()[2, 3, 4]) + '|' + P.TakeLog());
        Observer.Observe('integer [1,1,1]', Format(P.Get3()[1, 1, 1]));
        Observer.Observe('integer [2][3][4]', Format(P.Get3()[2][3][4]));
        Observer.Observe('integer [2,3][4]', Format(P.Get3()[2, 3][4]));
        Observer.Observe('integer [2][3,4]', Format(P.Get3()[2][3, 4]));
        Observer.Observe('row [2] length', Format(ArrayLen(P.Get3()[2])));
        Observer.Observe('row [2][3] length', Format(ArrayLen(P.Get3()[2][3])));
        Row := P.Get3()[2][3][1];
        Observer.Observe('row element', Format(Row));
        Observer.Observe('text', P.GetText3()[2, 3, 4]);
        Observer.Observe('decimal', Format(P.GetDecimal3()[2, 3, 4]));
        Observer.Observe('boolean', Format(P.GetBoolean3()[2, 3, 4]) + Format(P.GetBoolean3()[1, 1, 1]));
        Observer.Observe('date', Format(P.GetDate3()[2, 3, 4], 0, 9));
        Observer.Observe('guid', Format(P.GetGuid3()[2, 3, 4]));
        Observer.Expect('integer [2,3,4]', '234|G');
        Observer.Expect('integer [1,1,1]', '111');
        Observer.Expect('integer [2][3][4]', '234');
        Observer.Expect('integer [2,3][4]', '234');
        Observer.Expect('integer [2][3,4]', '234');
        Observer.Expect('row [2] length', '12');
        Observer.Expect('row [2][3] length', '4');
        Observer.Expect('row element', '231');
        Observer.Expect('text', 't234');
        Observer.Expect('decimal', '234.5');
        Observer.Expect('boolean', 'NoNo');
        Observer.Expect('date', '2030-03-02');
        Observer.Expect('guid', '{23400000-0000-0000-0000-000000000000}');
        Observer.Verify();
    end;

    [Test]
    procedure Dims3_Positions()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Dims Provider";
    begin
        P.Seed();
        ReadCell3(Observer, P, 0, 1, 1);
        ReadCell3(Observer, P, 3, 1, 1);
        ReadCell3(Observer, P, 1, 0, 1);
        ReadCell3(Observer, P, 1, 4, 1);
        ReadCell3(Observer, P, 1, 1, 0);
        ReadCell3(Observer, P, 1, 1, 5);
        ReadCell3(Observer, P, 0, 0, 0);
        ReadCell3(Observer, P, 3, 4, 5);
        ReadCell3(Observer, P, 2, 3, 4);
        ReadCell3(Observer, P, 2, 3, 5);
        ReadCell3(Observer, P, 2, 4, 4);
        ReadCell3(Observer, P, 3, 3, 4);
        ReadCell3(Observer, P, 1, 3, 4);
        ReadCell3(Observer, P, 2, 1, 1);
        Observer.Expect('cell 0,1,1|text', 'Index out of bounds.');
        Observer.Expect('cell 0,1,1|code', 'IndexOutOfBounds');
        Observer.Expect('cell 3,1,1|text', 'Index out of bounds.');
        Observer.Expect('cell 3,1,1|code', 'IndexOutOfBounds');
        Observer.Expect('cell 1,0,1|text', 'Index out of bounds.');
        Observer.Expect('cell 1,0,1|code', 'IndexOutOfBounds');
        Observer.Expect('cell 1,4,1|text', 'Index out of bounds.');
        Observer.Expect('cell 1,4,1|code', 'IndexOutOfBounds');
        Observer.Expect('cell 1,1,0|text', 'Index out of bounds.');
        Observer.Expect('cell 1,1,0|code', 'IndexOutOfBounds');
        Observer.Expect('cell 1,1,5|text', 'Index out of bounds.');
        Observer.Expect('cell 1,1,5|code', 'IndexOutOfBounds');
        Observer.Expect('cell 0,0,0|text', 'Index out of bounds.');
        Observer.Expect('cell 0,0,0|code', 'IndexOutOfBounds');
        Observer.Expect('cell 3,4,5|text', 'Index out of bounds.');
        Observer.Expect('cell 3,4,5|code', 'IndexOutOfBounds');
        Observer.Expect('cell 2,3,4', '234|G');
        Observer.Expect('cell 2,3,5|text', 'Index out of bounds.');
        Observer.Expect('cell 2,3,5|code', 'IndexOutOfBounds');
        Observer.Expect('cell 2,4,4|text', 'Index out of bounds.');
        Observer.Expect('cell 2,4,4|code', 'IndexOutOfBounds');
        Observer.Expect('cell 3,3,4|text', 'Index out of bounds.');
        Observer.Expect('cell 3,3,4|code', 'IndexOutOfBounds');
        Observer.Expect('cell 1,3,4', '134|G');
        Observer.Expect('cell 2,1,1', '211|G');
        Observer.Verify();
    end;

    [Test]
    procedure Dims3_Order()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Dims Provider";
        V: Integer;
    begin
        P.Seed();
        V := P.Get3()[2, 3, P.Change3() + 1];
        Observer.Observe('index call changes the element read', Format(V) + '|' + P.TakeLog());
        P.Seed();
        V := P.Get3()[2, 3, 4];
        Observer.Observe('element after a change call in a later statement', Format(V));
        Observer.Expect('index call changes the element read', '999|GB');
        Observer.Expect('element after a change call in a later statement', '234');
        Observer.Verify();
    end;

    [Test]
    procedure Dims10_Elements()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Dims Provider";
        X: array[10] of Integer;
        I: Integer;
    begin
        P.Seed();
        Observer.Observe('all ones', Format(P.Get10()[1, 1, 1, 1, 1, 1, 1, 1, 1, 1]) + '|' + P.TakeLog());
        Observer.Observe('all twos', Format(P.Get10()[2, 2, 2, 2, 2, 2, 2, 2, 2, 2]));
        Observer.Observe('alternating', Format(P.Get10()[1, 2, 1, 2, 1, 2, 1, 2, 1, 2]));
        Observer.Observe('zero element', Format(P.Get10()[1, 1, 1, 1, 1, 1, 1, 1, 1, 2]));
        for I := 1 to 10 do
            X[I] := 2;
        Observer.Observe('variables', Format(P.Get10()[X[1], X[2], X[3], X[4], X[5], X[6], X[7], X[8], X[9], X[10]]));
        Observer.Observe('row [2] length', Format(ArrayLen(P.Get10()[2])));
        Observer.Observe('row [2][2] length', Format(ArrayLen(P.Get10()[2][2])));
        Observer.Observe('nine of ten indexes (row of the last dimension)', Format(ArrayLen(P.Get10()[2, 2, 2, 2, 2, 2, 2, 2, 2])));
        Observer.Observe('guid', Format(P.GetGuid10()[2, 2, 2, 2, 2, 2, 2, 2, 2, 2]));
        Observer.Expect('all ones', '1|G');
        Observer.Expect('all twos', '222');
        Observer.Expect('alternating', '1212');
        Observer.Expect('zero element', '0');
        Observer.Expect('variables', '222');
        Observer.Expect('row [2] length', '512');
        Observer.Expect('row [2][2] length', '256');
        Observer.Expect('nine of ten indexes (row of the last dimension)', '2');
        Observer.Expect('guid', '{22222222-2222-2222-2222-222222222222}');
        Observer.Verify();
    end;

    [Test]
    procedure Dims10_Positions()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Dims Provider";
        X: array[10] of Integer;
        Pos: Integer;
        Val: Integer;
        I: Integer;
    begin
        P.Seed();
        for Pos := 1 to 10 do
            for Val := 0 to 3 do
                if Val <> 1 then begin
                    for I := 1 to 10 do
                        X[I] := 1;
                    X[Pos] := Val;
                    ReadCell10(Observer, P, X, 'dimension ' + Format(Pos) + ' = ' + Format(Val));
                end;
        for I := 1 to 10 do
            X[I] := 2;
        X[5] := 3;
        ReadCell10(Observer, P, X, 'all twos, middle = 3');
        X[5] := 0;
        ReadCell10(Observer, P, X, 'all twos, middle = 0');
        Observer.Expect('dimension 1 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 1 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 1 = 2', '0|G');
        Observer.Expect('dimension 1 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 1 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 2 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 2 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 2 = 2', '0|G');
        Observer.Expect('dimension 2 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 2 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 3 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 3 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 3 = 2', '0|G');
        Observer.Expect('dimension 3 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 3 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 4 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 4 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 4 = 2', '0|G');
        Observer.Expect('dimension 4 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 4 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 5 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 5 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 5 = 2', '0|G');
        Observer.Expect('dimension 5 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 5 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 6 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 6 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 6 = 2', '0|G');
        Observer.Expect('dimension 6 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 6 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 7 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 7 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 7 = 2', '0|G');
        Observer.Expect('dimension 7 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 7 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 8 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 8 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 8 = 2', '0|G');
        Observer.Expect('dimension 8 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 8 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 9 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 9 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 9 = 2', '0|G');
        Observer.Expect('dimension 9 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 9 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 10 = 0|text', 'Index out of bounds.');
        Observer.Expect('dimension 10 = 0|code', 'IndexOutOfBounds');
        Observer.Expect('dimension 10 = 2', '0|G');
        Observer.Expect('dimension 10 = 3|text', 'Index out of bounds.');
        Observer.Expect('dimension 10 = 3|code', 'IndexOutOfBounds');
        Observer.Expect('all twos, middle = 3|text', 'Index out of bounds.');
        Observer.Expect('all twos, middle = 3|code', 'IndexOutOfBounds');
        Observer.Expect('all twos, middle = 0|text', 'Index out of bounds.');
        Observer.Expect('all twos, middle = 0|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;


    var
        ResultInt: Text;

    local procedure ReadCell3(var Observer: Codeunit "Probe Observer"; var P: Codeunit "COL RetArr Dims Provider"; I: Integer; J: Integer; K: Integer)
    var
        Name: Text;
    begin
        Name := 'cell ' + Format(I) + ',' + Format(J) + ',' + Format(K);
        ClearLastError();
        if TryRead3(P, I, J, K) then
            Observer.Observe(Name, ResultInt + '|' + P.TakeLog())
        else
            Observer.ObserveError(Name);
        P.TakeLog();
    end;

    local procedure ReadCell10(var Observer: Codeunit "Probe Observer"; var P: Codeunit "COL RetArr Dims Provider"; var X: array[10] of Integer; Name: Text)
    begin
        ClearLastError();
        if TryRead10(P, X) then
            Observer.Observe(Name, ResultInt + '|' + P.TakeLog())
        else
            Observer.ObserveError(Name);
        P.TakeLog();
    end;

    [TryFunction]
    local procedure TryRead3(var P: Codeunit "COL RetArr Dims Provider"; I: Integer; J: Integer; K: Integer)
    begin
        ResultInt := Format(P.Get3()[I, J, K]);
    end;

    [TryFunction]
    local procedure TryRead10(var P: Codeunit "COL RetArr Dims Provider"; var X: array[10] of Integer)
    begin
        ResultInt := Format(P.Get10()[X[1], X[2], X[3], X[4], X[5], X[6], X[7], X[8], X[9], X[10]]);
    end;
}

codeunit 86008 "COL RetArr Forms Provider"
{
    var
        Ints: array[3] of Integer;
        Other: array[3] of Integer;
        Guids: array[2] of Guid;
        OtherGuids: array[2] of Guid;
        Log: Text;

    procedure Seed()
    begin
        Ints[1] := 10; Ints[2] := 20; Ints[3] := 30;
        Other[1] := 1; Other[2] := 2; Other[3] := 3;
        Evaluate(Guids[1], '{11111111-1111-1111-1111-111111111111}');
        Evaluate(Guids[2], '{22222222-2222-2222-2222-222222222222}');
        Evaluate(OtherGuids[1], '{aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa}');
        Evaluate(OtherGuids[2], '{bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb}');
        Log := '';
    end;
    procedure FillI(var A: array[3] of Integer)
    begin
        A[1] := 10; A[2] := 20; A[3] := 30;
    end;
    procedure FillG(var A: array[2] of Guid)
    begin
        Evaluate(A[1], '{11111111-1111-1111-1111-111111111111}');
        Evaluate(A[2], '{22222222-2222-2222-2222-222222222222}');
    end;
    procedure TakeLog() Result: Text
    begin
        Result := Log;
        Log := '';
    end;

    procedure GetI(): array[3] of Integer
    begin
        Log += 'G';
        exit(Ints);
    end;
    procedure Fwd1I(): array[3] of Integer
    begin
        Log += 'F';
        exit(GetI());
    end;
    procedure Fwd2I(): array[3] of Integer
    begin
        Log += 'H';
        exit(Fwd1I());
    end;
    procedure NamedElemI() R: array[3] of Integer
    var
        i: Integer;
    begin
        Log += 'E';
        for i := 1 to 3 do
            R[i] := Ints[i];
    end;
    procedure NamedCopyI() R: array[3] of Integer
    begin
        Log += 'C';
        CopyArray(R, Ints, 1);
    end;
    procedure NamedExitI() R: array[3] of Integer
    begin
        Log += 'X';
        exit(Ints);
    end;
    procedure LocalElemI(): array[3] of Integer
    var
        L: array[3] of Integer;
        i: Integer;
    begin
        Log += 'L';
        for i := 1 to 3 do
            L[i] := Ints[i];
        exit(L);
    end;
    procedure VarOfGlobalI(): array[3] of Integer
    begin
        Log += 'V';
        exit(EchoVarI(Ints));
    end;
    procedure ValOfGlobalI(): array[3] of Integer
    begin
        Log += 'P';
        exit(EchoValI(Ints));
    end;
    procedure EchoVarI(var A: array[3] of Integer): array[3] of Integer
    begin
        Log += 'r';
        exit(A);
    end;
    procedure EchoValI(A: array[3] of Integer): array[3] of Integer
    begin
        Log += 'v';
        exit(A);
    end;
    procedure BumpI(): Integer
    begin
        Log += 'B';
        Ints[2] := 99;
        exit(2);
    end;
    procedure WholeI(): Integer
    begin
        Log += 'A';
        CopyArray(Ints, Other, 1);
        exit(2);
    end;
    procedure BumpArrI(var A: array[3] of Integer): Integer
    begin
        Log += 'B';
        A[2] := 99;
        exit(2);
    end;
    procedure WholeArrI(var A: array[3] of Integer): Integer
    begin
        Log += 'A';
        CopyArray(A, Other, 1);
        exit(2);
    end;
    procedure DumpI(): Text
    begin
        exit(Format(Ints[1]) + ',' + Format(Ints[2]) + ',' + Format(Ints[3]));
    end;
    // plain assignment inside: does R := Global copy?  returns R[2] after a write to the global
    // does a returned result keep tracking the global after the call returned (caller assigns)?

    procedure GetG(): array[2] of Guid
    begin
        Log += 'G';
        exit(Guids);
    end;
    procedure Fwd1G(): array[2] of Guid
    begin
        Log += 'F';
        exit(GetG());
    end;
    procedure Fwd2G(): array[2] of Guid
    begin
        Log += 'H';
        exit(Fwd1G());
    end;
    procedure NamedElemG() R: array[2] of Guid
    var
        i: Integer;
    begin
        Log += 'E';
        for i := 1 to 2 do
            R[i] := Guids[i];
    end;
    procedure NamedCopyG() R: array[2] of Guid
    begin
        Log += 'C';
        CopyArray(R, Guids, 1);
    end;
    procedure NamedExitG() R: array[2] of Guid
    begin
        Log += 'X';
        exit(Guids);
    end;
    procedure LocalElemG(): array[2] of Guid
    var
        L: array[2] of Guid;
        i: Integer;
    begin
        Log += 'L';
        for i := 1 to 2 do
            L[i] := Guids[i];
        exit(L);
    end;
    procedure VarOfGlobalG(): array[2] of Guid
    begin
        Log += 'V';
        exit(EchoVarG(Guids));
    end;
    procedure ValOfGlobalG(): array[2] of Guid
    begin
        Log += 'P';
        exit(EchoValG(Guids));
    end;
    procedure EchoVarG(var A: array[2] of Guid): array[2] of Guid
    begin
        Log += 'r';
        exit(A);
    end;
    procedure EchoValG(A: array[2] of Guid): array[2] of Guid
    begin
        Log += 'v';
        exit(A);
    end;
    procedure BumpG(): Integer
    begin
        Log += 'B';
        Evaluate(Guids[2], '{99999999-9999-9999-9999-999999999999}');
        exit(2);
    end;
    procedure WholeG(): Integer
    begin
        Log += 'A';
        CopyArray(Guids, OtherGuids, 1);
        exit(2);
    end;
    procedure BumpArrG(var A: array[2] of Guid): Integer
    begin
        Log += 'B';
        Evaluate(A[2], '{99999999-9999-9999-9999-999999999999}');
        exit(2);
    end;
    procedure WholeArrG(var A: array[2] of Guid): Integer
    begin
        Log += 'A';
        CopyArray(A, OtherGuids, 1);
        exit(2);
    end;
    procedure DumpG(): Text
    begin
        exit(Format(Guids[1]) + ',' + Format(Guids[2]));
    end;
    // plain assignment inside: does R := Global copy?  returns R[2] after a write to the global
    // does a returned result keep tracking the global after the call returned (caller assigns)?

    procedure EchoShortVar(var A: array[3] of Integer): array[3] of Integer
    begin
        Log += 'S';
        exit(A);
    end;
}

// local object: the tests of the return forms
codeunit 86009 "COL RetArr Forms Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        P: Codeunit "COL RetArr Forms Provider";
        Observer: Codeunit "Probe Observer";
        ResultInt: Integer;

    local procedure RgI(Name: Text; V: Integer)
    begin
        Observer.Observe(Name, Format(V) + '|' + P.TakeLog() + '|' + P.DumpI());
    end;

    local procedure RaI(Name: Text; V: Integer; var A: array[3] of Integer)
    var
        S: Text;
        i: Integer;
    begin
        for i := 1 to 3 do
            S += Format(A[i]) + ',';
        Observer.Observe(Name, Format(V) + '|' + P.TakeLog() + '|' + P.DumpI() + '|' + S);
    end;

    local procedure RgG(Name: Text; V: Guid)
    begin
        Observer.Observe(Name, Format(V) + '|' + P.TakeLog() + '|' + P.DumpG());
    end;

    local procedure RaG(Name: Text; V: Guid; var A: array[2] of Guid)
    var
        S: Text;
        i: Integer;
    begin
        for i := 1 to 2 do
            S += Format(A[i]) + ',';
        Observer.Observe(Name, Format(V) + '|' + P.TakeLog() + '|' + P.DumpG() + '|' + S);
    end;

    [Test]
    procedure ExitGlobal_Integer()
    var
        V: Integer;
    begin
        P.Seed();
        V := P.GetI()[P.BumpI()];
        RgI('Bump', V);
        P.Seed();
        V := P.GetI()[P.WholeI()];
        RgI('Whole', V);
        Observer.Expect('Bump', '99|GB|10,99,30');
        Observer.Expect('Whole', '2|GA|1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure NamedElem_Integer()
    var
        V: Integer;
    begin
        P.Seed();
        V := P.NamedElemI()[P.BumpI()];
        RgI('Bump', V);
        P.Seed();
        V := P.NamedElemI()[P.WholeI()];
        RgI('Whole', V);
        Observer.Expect('Bump', '20|EB|10,99,30');
        Observer.Expect('Whole', '20|EA|1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure NamedCopy_Integer()
    var
        V: Integer;
    begin
        P.Seed();
        V := P.NamedCopyI()[P.BumpI()];
        RgI('Bump', V);
        P.Seed();
        V := P.NamedCopyI()[P.WholeI()];
        RgI('Whole', V);
        Observer.Expect('Bump', '20|CB|10,99,30');
        Observer.Expect('Whole', '20|CA|1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure NamedExit_Integer()
    var
        V: Integer;
    begin
        P.Seed();
        V := P.NamedExitI()[P.BumpI()];
        RgI('Bump', V);
        P.Seed();
        V := P.NamedExitI()[P.WholeI()];
        RgI('Whole', V);
        Observer.Expect('Bump', '99|XB|10,99,30');
        Observer.Expect('Whole', '2|XA|1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure Fwd1_Integer()
    var
        V: Integer;
    begin
        P.Seed();
        V := P.Fwd1I()[P.BumpI()];
        RgI('Bump', V);
        P.Seed();
        V := P.Fwd1I()[P.WholeI()];
        RgI('Whole', V);
        Observer.Expect('Bump', '99|FGB|10,99,30');
        Observer.Expect('Whole', '2|FGA|1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure Fwd2_Integer()
    var
        V: Integer;
    begin
        P.Seed();
        V := P.Fwd2I()[P.BumpI()];
        RgI('Bump', V);
        P.Seed();
        V := P.Fwd2I()[P.WholeI()];
        RgI('Whole', V);
        Observer.Expect('Bump', '99|HFGB|10,99,30');
        Observer.Expect('Whole', '2|HFGA|1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure LocalElem_Integer()
    var
        V: Integer;
    begin
        P.Seed();
        V := P.LocalElemI()[P.BumpI()];
        RgI('Bump', V);
        P.Seed();
        V := P.LocalElemI()[P.WholeI()];
        RgI('Whole', V);
        Observer.Expect('Bump', '20|LB|10,99,30');
        Observer.Expect('Whole', '20|LA|1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure VarOfGlobal_Integer()
    var
        V: Integer;
    begin
        P.Seed();
        V := P.VarOfGlobalI()[P.BumpI()];
        RgI('Bump', V);
        P.Seed();
        V := P.VarOfGlobalI()[P.WholeI()];
        RgI('Whole', V);
        Observer.Expect('Bump', '99|VrB|10,99,30');
        Observer.Expect('Whole', '2|VrA|1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure ValOfGlobal_Integer()
    var
        V: Integer;
    begin
        P.Seed();
        V := P.ValOfGlobalI()[P.BumpI()];
        RgI('Bump', V);
        P.Seed();
        V := P.ValOfGlobalI()[P.WholeI()];
        RgI('Whole', V);
        Observer.Expect('Bump', '20|PvB|10,99,30');
        Observer.Expect('Whole', '20|PvA|1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure EchoVar_Integer()
    var
        V: Integer;
        A: array[3] of Integer;
    begin
        P.Seed();
        P.FillI(A);
        V := P.EchoVarI(A)[P.BumpArrI(A)];
        RaI('Bump', V, A);
        P.Seed();
        P.FillI(A);
        V := P.EchoVarI(A)[P.WholeArrI(A)];
        RaI('Whole', V, A);
        Observer.Expect('Bump', '99|rB|10,20,30|10,99,30,');
        Observer.Expect('Whole', '2|rA|10,20,30|1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure EchoVal_Integer()
    var
        V: Integer;
        A: array[3] of Integer;
    begin
        P.Seed();
        P.FillI(A);
        V := P.EchoValI(A)[P.BumpArrI(A)];
        RaI('Bump', V, A);
        P.Seed();
        P.FillI(A);
        V := P.EchoValI(A)[P.WholeArrI(A)];
        RaI('Whole', V, A);
        Observer.Expect('Bump', '20|vB|10,20,30|10,99,30,');
        Observer.Expect('Whole', '20|vA|10,20,30|1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure ExitGlobal_Guid()
    var
        V: Guid;
    begin
        P.Seed();
        V := P.GetG()[P.BumpG()];
        RgG('Bump', V);
        P.Seed();
        V := P.GetG()[P.WholeG()];
        RgG('Whole', V);
        Observer.Expect('Bump', '{99999999-9999-9999-9999-999999999999}|GB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('Whole', '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|GA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Verify();
    end;

    [Test]
    procedure NamedElem_Guid()
    var
        V: Guid;
    begin
        P.Seed();
        V := P.NamedElemG()[P.BumpG()];
        RgG('Bump', V);
        P.Seed();
        V := P.NamedElemG()[P.WholeG()];
        RgG('Whole', V);
        Observer.Expect('Bump', '{22222222-2222-2222-2222-222222222222}|EB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('Whole', '{22222222-2222-2222-2222-222222222222}|EA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Verify();
    end;

    [Test]
    procedure NamedCopy_Guid()
    var
        V: Guid;
    begin
        P.Seed();
        V := P.NamedCopyG()[P.BumpG()];
        RgG('Bump', V);
        P.Seed();
        V := P.NamedCopyG()[P.WholeG()];
        RgG('Whole', V);
        Observer.Expect('Bump', '{22222222-2222-2222-2222-222222222222}|CB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('Whole', '{22222222-2222-2222-2222-222222222222}|CA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Verify();
    end;

    [Test]
    procedure NamedExit_Guid()
    var
        V: Guid;
    begin
        P.Seed();
        V := P.NamedExitG()[P.BumpG()];
        RgG('Bump', V);
        P.Seed();
        V := P.NamedExitG()[P.WholeG()];
        RgG('Whole', V);
        Observer.Expect('Bump', '{99999999-9999-9999-9999-999999999999}|XB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('Whole', '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|XA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Verify();
    end;

    [Test]
    procedure Fwd1_Guid()
    var
        V: Guid;
    begin
        P.Seed();
        V := P.Fwd1G()[P.BumpG()];
        RgG('Bump', V);
        P.Seed();
        V := P.Fwd1G()[P.WholeG()];
        RgG('Whole', V);
        Observer.Expect('Bump', '{99999999-9999-9999-9999-999999999999}|FGB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('Whole', '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|FGA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Verify();
    end;

    [Test]
    procedure Fwd2_Guid()
    var
        V: Guid;
    begin
        P.Seed();
        V := P.Fwd2G()[P.BumpG()];
        RgG('Bump', V);
        P.Seed();
        V := P.Fwd2G()[P.WholeG()];
        RgG('Whole', V);
        Observer.Expect('Bump', '{99999999-9999-9999-9999-999999999999}|HFGB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('Whole', '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|HFGA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Verify();
    end;

    [Test]
    procedure LocalElem_Guid()
    var
        V: Guid;
    begin
        P.Seed();
        V := P.LocalElemG()[P.BumpG()];
        RgG('Bump', V);
        P.Seed();
        V := P.LocalElemG()[P.WholeG()];
        RgG('Whole', V);
        Observer.Expect('Bump', '{22222222-2222-2222-2222-222222222222}|LB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('Whole', '{22222222-2222-2222-2222-222222222222}|LA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Verify();
    end;

    [Test]
    procedure VarOfGlobal_Guid()
    var
        V: Guid;
    begin
        P.Seed();
        V := P.VarOfGlobalG()[P.BumpG()];
        RgG('Bump', V);
        P.Seed();
        V := P.VarOfGlobalG()[P.WholeG()];
        RgG('Whole', V);
        Observer.Expect('Bump', '{99999999-9999-9999-9999-999999999999}|VrB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('Whole', '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|VrA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Verify();
    end;

    [Test]
    procedure ValOfGlobal_Guid()
    var
        V: Guid;
    begin
        P.Seed();
        V := P.ValOfGlobalG()[P.BumpG()];
        RgG('Bump', V);
        P.Seed();
        V := P.ValOfGlobalG()[P.WholeG()];
        RgG('Whole', V);
        Observer.Expect('Bump', '{22222222-2222-2222-2222-222222222222}|PvB|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('Whole', '{22222222-2222-2222-2222-222222222222}|PvA|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}');
        Observer.Verify();
    end;

    [Test]
    procedure EchoVar_Guid()
    var
        V: Guid;
        A: array[2] of Guid;
    begin
        P.Seed();
        P.FillG(A);
        V := P.EchoVarG(A)[P.BumpArrG(A)];
        RaG('Bump', V, A);
        P.Seed();
        P.FillG(A);
        V := P.EchoVarG(A)[P.WholeArrG(A)];
        RaG('Whole', V, A);
        Observer.Expect('Bump', '{99999999-9999-9999-9999-999999999999}|rB|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999},');
        Observer.Expect('Whole', '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}|rA|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB},');
        Observer.Verify();
    end;

    [Test]
    procedure EchoVal_Guid()
    var
        V: Guid;
        A: array[2] of Guid;
    begin
        P.Seed();
        P.FillG(A);
        V := P.EchoValG(A)[P.BumpArrG(A)];
        RaG('Bump', V, A);
        P.Seed();
        P.FillG(A);
        V := P.EchoValG(A)[P.WholeArrG(A)];
        RaG('Whole', V, A);
        Observer.Expect('Bump', '{22222222-2222-2222-2222-222222222222}|vB|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{11111111-1111-1111-1111-111111111111},{99999999-9999-9999-9999-999999999999},');
        Observer.Expect('Whole', '{22222222-2222-2222-2222-222222222222}|vA|{11111111-1111-1111-1111-111111111111},{22222222-2222-2222-2222-222222222222}|{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA},{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB},');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadShort(var S: array[2] of Integer; I: Integer)
    begin
        ResultInt := P.EchoShortVar(S)[I];
    end;

    [Test]
    procedure ShortVarArray_Integer()
    var
        S: array[2] of Integer;
        I: Integer;
    begin
        P.Seed();
        S[1] := 5;
        S[2] := 6;
        for I := 1 to 4 do begin
            ClearLastError();
            if TryReadShort(S, I) then
                Observer.Observe('index ' + Format(I), Format(ResultInt))
            else
                Observer.ObserveError('index ' + Format(I));
        end;
        Observer.Observe('length after', Format(ArrayLen(S)));
        Observer.Observe('log', P.TakeLog());
        Observer.Expect('index 1', '5');
        Observer.Expect('index 2', '6');
        Observer.Expect('index 3|text', 'Index out of bounds.');
        Observer.Expect('index 3|code', 'IndexOutOfBounds');
        Observer.Expect('index 4|text', 'Index out of bounds.');
        Observer.Expect('index 4|code', 'IndexOutOfBounds');
        Observer.Expect('length after', '2');
        Observer.Expect('log', 'SSSS');
        Observer.Verify();
    end;
}
