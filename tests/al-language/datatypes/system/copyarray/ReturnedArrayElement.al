// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copyarray-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; own interface, table and codeunits 86000 to 86004
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642 (an element of the array a procedure returns, P.GetInts()[2]); measured
//   locally on BC 27.5, 28.5 and 29.0 with the same values on all three; the pull request CI run confirms them.
// Result:
//   - Receiver. The element read works for every receiver of the procedure: a local variable, a global variable, a codeunit
//     parameter (by value and by var), an element of an array of codeunits, `this`, a plain call inside the codeunit, an interface
//     variable, the call result of an interface-returning procedure and a record method. Integer and Guid results, and Text[10],
//     Decimal, Boolean and Date. The provider procedure runs once per read.
//   - Position. Index -1, 0 and length + 1 raise 'Index out of bounds.' (code IndexOutOfBounds), exactly the text and code of the same
//     read on a local array; index 1 and the length work. A literal index and a variable index behave alike, for Integer, Guid and
//     both indexes of a two-dimensional result. The procedure has already run when the error is raised.
//   - Order. The procedure is called first, the index after it. A call argument is evaluated before the procedure, the index after it.
//   - exit(Global) returns the global array itself: a change made by the index expression is read (99), and a write through the
//     result (assign, var parameter, Clear) reaches the provider. A named result is a copy made at the call: the read shows the
//     value from before the index expression ran (20), and a write does not reach the provider.
//   - A two-dimensional result: [2][3] reads one element, [2] is a row (ArrayLen 3).
//   - An index that is a Decimal value raises ConversionCast, a Text index 'a' or '2' raises IndexOutOfBounds.
//   - Does not compile: a Boolean index (AL0122), two indexes on a one-dimensional result (AL0144).
// BC versions: 27.5, 28.5, 29.0
// Lead: al-runner PR 10642 (reads of an element of a returned array, takes over PR 9891); the neighbor cell of
//   Y66CopyArrayFnResult.al "element read" and "provider after element assign".

// local object: the interface whose methods return arrays; no shared fixture has one
interface "COL RetArr Source"
{
    procedure Values(): array[3] of Integer;
    procedure GuidValues(): array[2] of Guid;
}

// local object: implements the interface above, the receiver of the interface cells
codeunit 86000 "COL RetArr Source Impl" implements "COL RetArr Source"
{
    procedure Values() R: array[3] of Integer
    begin
        R[1] := 41;
        R[2] := 42;
        R[3] := 43;
    end;

    procedure GuidValues() R: array[2] of Guid
    begin
        Evaluate(R[1], '{51515151-5151-5151-5151-515151515151}');
        Evaluate(R[2], '{52525252-5252-5252-5252-525252525252}');
    end;

    procedure ViaInterface(): Interface "COL RetArr Source"
    var
        Impl: Codeunit "COL RetArr Source Impl";
    begin
        exit(Impl);
    end;
}

// local object: a temporary table with a procedure that returns an array, the receiver of the record cell
table 86001 "COL RetArr Rec"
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

    procedure GetInts() R: array[3] of Integer
    begin
        R[1] := 61;
        R[2] := 62;
        R[3] := 63;
    end;
}

// local object: the receiver: procedures that return an array (as exit(Global) and as a named result) and log their calls
codeunit 86002 "COL RetArr Provider"
{
    var
        Ints: array[3] of Integer;
        Guids: array[2] of Guid;
        Texts: array[2] of Text[10];
        Decs: array[2] of Decimal;
        Bools: array[2] of Boolean;
        Dates: array[2] of Date;
        Grid: array[2, 3] of Integer;
        Log: Text;
        Counter: Integer;

    procedure Seed()
    begin
        Ints[1] := 10;
        Ints[2] := 20;
        Ints[3] := 30;
        Evaluate(Guids[1], '{11111111-1111-1111-1111-111111111111}');
        Evaluate(Guids[2], '{22222222-2222-2222-2222-222222222222}');
        Texts[1] := 'ab';
        Texts[2] := 'cdefghij';
        Decs[1] := 1.5;
        Decs[2] := 2.25;
        Bools[1] := false;
        Bools[2] := true;
        Dates[1] := 20260101D;
        Dates[2] := 20260202D;
        Grid[1, 1] := 11;
        Grid[1, 2] := 12;
        Grid[1, 3] := 13;
        Grid[2, 1] := 21;
        Grid[2, 2] := 22;
        Grid[2, 3] := 23;
        Log := '';
        Counter := 0;
    end;

    procedure TakeLog() Result: Text
    begin
        Result := Log;
        Log := '';
    end;

    procedure GetInts(): array[3] of Integer
    begin
        Log += 'G';
        exit(Ints);
    end;

    procedure GetNamedInts() R: array[3] of Integer
    begin
        Log += 'R';
        CopyArray(R, Ints, 1);
    end;

    procedure GetIntsArg(Dummy: Integer): array[3] of Integer
    begin
        Log += 'G';
        exit(Ints);
    end;

    procedure GetNamedIntsArg(Dummy: Integer) R: array[3] of Integer
    begin
        Log += 'R';
        CopyArray(R, Ints, 1);
    end;

    procedure GetGuids(): array[2] of Guid
    begin
        Log += 'G';
        exit(Guids);
    end;

    procedure GetNamedGuids() R: array[2] of Guid
    begin
        Log += 'R';
        CopyArray(R, Guids, 1);
    end;

    procedure GetTexts(): array[2] of Text[10]
    begin
        exit(Texts);
    end;

    procedure GetDecimals(): array[2] of Decimal
    begin
        exit(Decs);
    end;

    procedure GetBooleans(): array[2] of Boolean
    begin
        exit(Bools);
    end;

    procedure GetDates(): array[2] of Date
    begin
        exit(Dates);
    end;

    procedure GetGrid(): array[2, 3] of Integer
    begin
        exit(Grid);
    end;

    // Changes the array the other procedures return, and says it ran.
    procedure Bump(): Integer
    begin
        Log += 'B';
        Ints[2] := 99;
        exit(2);
    end;

    procedure BumpGuid(): Integer
    begin
        Log += 'B';
        Evaluate(Guids[2], '{99999999-9999-9999-9999-999999999999}');
        exit(2);
    end;

    procedure Next(): Integer
    begin
        Log += 'A';
        Counter += 1;
        exit(Counter);
    end;

    procedure Current(): Integer
    begin
        Log += 'C';
        exit(Counter);
    end;

    procedure SetSeven(var X: Integer)
    begin
        X := 77;
    end;

    procedure ViaThisInt(): Integer
    begin
        exit(this.GetInts()[2]);
    end;

    procedure ViaSelfInt(): Integer
    begin
        exit(GetInts()[2]);
    end;

    procedure ViaThisGuid(): Text
    begin
        exit(Format(this.GetGuids()[1]));
    end;

    procedure ViaSelfGuid(): Text
    begin
        exit(Format(GetGuids()[1]));
    end;

    procedure ViaThisNamed(): Integer
    begin
        exit(this.GetNamedInts()[2]);
    end;

    procedure ViaSelfNamed(): Integer
    begin
        exit(GetNamedInts()[2]);
    end;
}

// local object: the tests of this probe
codeunit 86003 "COL RetArr Receivers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GlobalProvider: Codeunit "COL RetArr Provider";
        ResultInt: Text;
        ResultGuid: Text;

    [Test]
    procedure Receiver_Integer()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        Ps: array[2] of Codeunit "COL RetArr Provider";
        Impl: Codeunit "COL RetArr Source Impl";
        Src: Interface "COL RetArr Source";
        Rec: Record "COL RetArr Rec" temporary;
    begin
        P.Seed();
        GlobalProvider.Seed();
        Ps[1].Seed();
        Cell(Observer, 'local variable', Format(P.GetInts()[2]), P);
        Cell(Observer, 'global variable', Format(GlobalProvider.GetInts()[2]), GlobalProvider);
        Cell(Observer, 'parameter by value', Format(ByValue(P)), P);
        Cell(Observer, 'parameter by var', Format(ByVar(P)), P);
        Cell(Observer, 'this', Format(P.ViaThisInt()), P);
        Cell(Observer, 'own call', Format(P.ViaSelfInt()), P);
        Cell(Observer, 'array element', Format(Ps[1].GetInts()[2]), Ps[1]);
        Cell(Observer, 'this named', Format(P.ViaThisNamed()), P);
        Cell(Observer, 'own call named', Format(P.ViaSelfNamed()), P);
        Cell(Observer, 'named result', Format(P.GetNamedInts()[2]), P);
        Src := Impl;
        Observer.Observe('interface variable', Format(Src.Values()[2]));
        Observer.Observe('interface call result', Format(Impl.ViaInterface().Values()[2]));
        Observer.Observe('record method', Format(Rec.GetInts()[2]));
        Observer.Expect('local variable', '20|G');
        Observer.Expect('global variable', '20|G');
        Observer.Expect('parameter by value', '20|G');
        Observer.Expect('parameter by var', '20|G');
        Observer.Expect('this', '20|G');
        Observer.Expect('own call', '20|G');
        Observer.Expect('array element', '20|G');
        Observer.Expect('this named', '20|R');
        Observer.Expect('own call named', '20|R');
        Observer.Expect('named result', '20|R');
        Observer.Expect('interface variable', '42');
        Observer.Expect('interface call result', '42');
        Observer.Expect('record method', '62');
        Observer.Verify();
    end;

    [Test]
    procedure Receiver_Guid()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        Ps: array[2] of Codeunit "COL RetArr Provider";
        Impl: Codeunit "COL RetArr Source Impl";
        Src: Interface "COL RetArr Source";
    begin
        P.Seed();
        GlobalProvider.Seed();
        Ps[1].Seed();
        Cell(Observer, 'local variable', Format(P.GetGuids()[1]), P);
        Cell(Observer, 'local variable last', Format(P.GetGuids()[2]), P);
        Cell(Observer, 'global variable', Format(GlobalProvider.GetGuids()[1]), GlobalProvider);
        Cell(Observer, 'parameter by value', ByValueGuid(P), P);
        Cell(Observer, 'parameter by var', ByVarGuid(P), P);
        Cell(Observer, 'this', P.ViaThisGuid(), P);
        Cell(Observer, 'own call', P.ViaSelfGuid(), P);
        Cell(Observer, 'array element', Format(Ps[1].GetGuids()[1]), Ps[1]);
        Cell(Observer, 'named result', Format(P.GetNamedGuids()[1]), P);
        Src := Impl;
        Observer.Observe('interface variable', Format(Src.GuidValues()[1]));
        Observer.Observe('interface call result', Format(Impl.ViaInterface().GuidValues()[2]));
        Observer.Expect('local variable', '{11111111-1111-1111-1111-111111111111}|G');
        Observer.Expect('local variable last', '{22222222-2222-2222-2222-222222222222}|G');
        Observer.Expect('global variable', '{11111111-1111-1111-1111-111111111111}|G');
        Observer.Expect('parameter by value', '{11111111-1111-1111-1111-111111111111}|G');
        Observer.Expect('parameter by var', '{11111111-1111-1111-1111-111111111111}|G');
        Observer.Expect('this', '{11111111-1111-1111-1111-111111111111}|G');
        Observer.Expect('own call', '{11111111-1111-1111-1111-111111111111}|G');
        Observer.Expect('array element', '{11111111-1111-1111-1111-111111111111}|G');
        Observer.Expect('named result', '{11111111-1111-1111-1111-111111111111}|R');
        Observer.Expect('interface variable', '{51515151-5151-5151-5151-515151515151}');
        Observer.Expect('interface call result', '{52525252-5252-5252-5252-525252525252}');
        Observer.Verify();
    end;

    [Test]
    procedure ElementTypes()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
    begin
        P.Seed();
        Observer.Observe('text', P.GetTexts()[2]);
        Observer.Observe('text length', Format(StrLen(P.GetTexts()[2])));
        Observer.Observe('decimal', Format(P.GetDecimals()[2]));
        Observer.Observe('boolean', Format(P.GetBooleans()[2]));
        Observer.Observe('date', Format(P.GetDates()[2], 0, 9));
        Observer.Observe('grid two indexes', Format(P.GetGrid()[2, 3]));
        Observer.Observe('grid first', Format(P.GetGrid()[1, 1]));
        Observer.Expect('text', 'cdefghij');
        Observer.Expect('text length', '8');
        Observer.Expect('decimal', '2.25');
        Observer.Expect('boolean', 'Yes');
        Observer.Expect('date', '2026-02-02');
        Observer.Expect('grid two indexes', '23');
        Observer.Expect('grid first', '11');
        Observer.Verify();
    end;

    [Test]
    procedure UseSites()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        I: Integer;
        Sum: Integer;
    begin
        P.Seed();
        Sum := P.GetInts()[1] + P.GetInts()[3];
        Observer.Observe('sum', Format(Sum));
        Observer.Observe('log', P.TakeLog());
        Observer.Observe('as argument', Format(Twice(P.GetInts()[2])));
        Observer.Observe('condition', Format(P.GetInts()[2] = 20));
        case P.GetInts()[3] of
            30:
                Observer.Observe('case', 'thirty');
            else
                Observer.Observe('case', 'other');
        end;
        I := 2;
        Observer.Observe('variable index', Format(P.GetInts()[I]));
        Observer.Observe('expression index', Format(P.GetInts()[I + 1]));
        Observer.Observe('expression index log', P.TakeLog());
        Observer.Observe('nested', Format(P.GetInts()[P.GetInts()[1] div 5]));
        Observer.Observe('nested log', P.TakeLog());
        Observer.Observe('in loop', LoopSum(P));
        Observer.Observe('in loop log', P.TakeLog());
        Observer.Expect('sum', '40');
        Observer.Expect('log', 'GG');
        Observer.Expect('as argument', '40');
        Observer.Expect('condition', 'Yes');
        Observer.Expect('case', 'thirty');
        Observer.Expect('variable index', '20');
        Observer.Expect('expression index', '30');
        Observer.Expect('expression index log', 'GGGGG');
        Observer.Expect('nested', '20');
        Observer.Expect('nested log', 'GG');
        Observer.Expect('in loop', '60');
        Observer.Expect('in loop log', 'GGG');
        Observer.Verify();
    end;

    [Test]
    procedure Order_ExitGlobal()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        V: Integer;
    begin
        P.Seed();
        V := P.GetInts()[P.Bump()];
        Observer.Observe('index with side effect', Format(V));
        Observer.Observe('log', P.TakeLog());
        P.Seed();
        V := P.GetIntsArg(0)[P.Bump()];
        Observer.Observe('with argument', Format(V));
        Observer.Observe('with argument log', P.TakeLog());
        P.Seed();
        V := P.GetIntsArg(P.Next())[P.Current()];
        Observer.Observe('argument and index read the same state', Format(V));
        Observer.Observe('argument and index log', P.TakeLog());
        Observer.Expect('index with side effect', '99');
        Observer.Expect('log', 'GB');
        Observer.Expect('with argument', '99');
        Observer.Expect('with argument log', 'GB');
        Observer.Expect('argument and index read the same state', '10');
        Observer.Expect('argument and index log', 'AGC');
        Observer.Verify();
    end;

    [Test]
    procedure Order_NamedResult()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        V: Integer;
    begin
        P.Seed();
        V := P.GetNamedInts()[P.Bump()];
        Observer.Observe('index with side effect', Format(V));
        Observer.Observe('log', P.TakeLog());
        P.Seed();
        V := P.GetNamedIntsArg(0)[P.Bump()];
        Observer.Observe('with argument', Format(V));
        Observer.Observe('with argument log', P.TakeLog());
        P.Seed();
        V := P.GetNamedIntsArg(P.Next())[P.Current()];
        Observer.Observe('argument and index read the same state', Format(V));
        Observer.Observe('argument and index log', P.TakeLog());
        Observer.Expect('index with side effect', '20');
        Observer.Expect('log', 'RB');
        Observer.Expect('with argument', '20');
        Observer.Expect('with argument log', 'RB');
        Observer.Expect('argument and index read the same state', '10');
        Observer.Expect('argument and index log', 'ARC');
        Observer.Verify();
    end;

    [Test]
    procedure Order_Guid()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        G: Guid;
    begin
        P.Seed();
        G := P.GetGuids()[P.BumpGuid()];
        Observer.Observe('exit global', Format(G));
        Observer.Observe('exit global log', P.TakeLog());
        P.Seed();
        G := P.GetNamedGuids()[P.BumpGuid()];
        Observer.Observe('named result', Format(G));
        Observer.Observe('named result log', P.TakeLog());
        Observer.Expect('exit global', '{99999999-9999-9999-9999-999999999999}');
        Observer.Expect('exit global log', 'GB');
        Observer.Expect('named result', '{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('named result log', 'RB');
        Observer.Verify();
    end;

    [Test]
    procedure Index_Integer_Variable()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        LocalArr: array[3] of Integer;
        I: Integer;
        FromReturned: Text;
        FromLocal: Text;
    begin
        P.Seed();
        for I := -1 to 4 do begin
            ClearLastError();
            if TryReadInt(P, I) then
                Observer.Observe('index ' + Format(I), ResultInt)
            else begin
                FromReturned := GetLastErrorText();
                Observer.Observe('index ' + Format(I) + ' stack contains text', Format(StrPos(GetLastErrorText(true), FromReturned) > 0));
                Observer.ObserveError('index ' + Format(I));
                FromLocal := '';
                if not TryReadLocalInt(LocalArr, I) then
                    FromLocal := GetLastErrorText();
                Observer.Observe('index ' + Format(I) + ' same text as local array', Format(FromReturned = FromLocal));
                ClearLastError();
            end;
            Observer.Observe('index ' + Format(I) + ' log', P.TakeLog());
        end;
        Observer.Expect('index -1 stack contains text', 'Yes');
        Observer.Expect('index -1|text', 'Index out of bounds.');
        Observer.Expect('index -1|code', 'IndexOutOfBounds');
        Observer.Expect('index -1 same text as local array', 'Yes');
        Observer.Expect('index -1 log', 'G');
        Observer.Expect('index 0 stack contains text', 'Yes');
        Observer.Expect('index 0|text', 'Index out of bounds.');
        Observer.Expect('index 0|code', 'IndexOutOfBounds');
        Observer.Expect('index 0 same text as local array', 'Yes');
        Observer.Expect('index 0 log', 'G');
        Observer.Expect('index 1', '10');
        Observer.Expect('index 1 log', 'G');
        Observer.Expect('index 2', '20');
        Observer.Expect('index 2 log', 'G');
        Observer.Expect('index 3', '30');
        Observer.Expect('index 3 log', 'G');
        Observer.Expect('index 4 stack contains text', 'Yes');
        Observer.Expect('index 4|text', 'Index out of bounds.');
        Observer.Expect('index 4|code', 'IndexOutOfBounds');
        Observer.Expect('index 4 same text as local array', 'Yes');
        Observer.Expect('index 4 log', 'G');
        Observer.Verify();
    end;

    [Test]
    procedure Index_Guid_Variable()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        LocalArr: array[2] of Guid;
        I: Integer;
        FromReturned: Text;
        FromLocal: Text;
    begin
        P.Seed();
        for I := -1 to 3 do begin
            ClearLastError();
            if TryReadGuid(P, I) then
                Observer.Observe('index ' + Format(I), ResultGuid)
            else begin
                FromReturned := GetLastErrorText();
                Observer.ObserveError('index ' + Format(I));
                FromLocal := '';
                if not TryReadLocalGuid(LocalArr, I) then
                    FromLocal := GetLastErrorText();
                Observer.Observe('index ' + Format(I) + ' same text as local array', Format(FromReturned = FromLocal));
                ClearLastError();
            end;
            Observer.Observe('index ' + Format(I) + ' log', P.TakeLog());
        end;
        Observer.Expect('index -1|text', 'Index out of bounds.');
        Observer.Expect('index -1|code', 'IndexOutOfBounds');
        Observer.Expect('index -1 same text as local array', 'Yes');
        Observer.Expect('index -1 log', 'G');
        Observer.Expect('index 0|text', 'Index out of bounds.');
        Observer.Expect('index 0|code', 'IndexOutOfBounds');
        Observer.Expect('index 0 same text as local array', 'Yes');
        Observer.Expect('index 0 log', 'G');
        Observer.Expect('index 1', '{11111111-1111-1111-1111-111111111111}');
        Observer.Expect('index 1 log', 'G');
        Observer.Expect('index 2', '{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('index 2 log', 'G');
        Observer.Expect('index 3|text', 'Index out of bounds.');
        Observer.Expect('index 3|code', 'IndexOutOfBounds');
        Observer.Expect('index 3 same text as local array', 'Yes');
        Observer.Expect('index 3 log', 'G');
        Observer.Verify();
    end;

    [Test]
    procedure Index_Integer_Literal()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        I: Integer;
    begin
        P.Seed();
        for I := 1 to 5 do begin
            ClearLastError();
            if TryLiteralInt(P, I) then
                Observer.Observe('literal case ' + Format(I), ResultInt)
            else
                Observer.ObserveError('literal case ' + Format(I));
            Observer.Observe('literal case ' + Format(I) + ' log', P.TakeLog());
        end;
        Observer.Expect('literal case 1|text', 'Index out of bounds.');
        Observer.Expect('literal case 1|code', 'IndexOutOfBounds');
        Observer.Expect('literal case 1 log', 'G');
        Observer.Expect('literal case 2|text', 'Index out of bounds.');
        Observer.Expect('literal case 2|code', 'IndexOutOfBounds');
        Observer.Expect('literal case 2 log', 'G');
        Observer.Expect('literal case 3', '10');
        Observer.Expect('literal case 3 log', 'G');
        Observer.Expect('literal case 4', '30');
        Observer.Expect('literal case 4 log', 'G');
        Observer.Expect('literal case 5|text', 'Index out of bounds.');
        Observer.Expect('literal case 5|code', 'IndexOutOfBounds');
        Observer.Expect('literal case 5 log', 'G');
        Observer.Verify();
    end;

    [Test]
    procedure Index_Guid_Literal()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        I: Integer;
    begin
        P.Seed();
        for I := 1 to 5 do begin
            ClearLastError();
            if TryLiteralGuid(P, I) then
                Observer.Observe('literal case ' + Format(I), ResultGuid)
            else
                Observer.ObserveError('literal case ' + Format(I));
            Observer.Observe('literal case ' + Format(I) + ' log', P.TakeLog());
        end;
        Observer.Expect('literal case 1|text', 'Index out of bounds.');
        Observer.Expect('literal case 1|code', 'IndexOutOfBounds');
        Observer.Expect('literal case 1 log', 'G');
        Observer.Expect('literal case 2|text', 'Index out of bounds.');
        Observer.Expect('literal case 2|code', 'IndexOutOfBounds');
        Observer.Expect('literal case 2 log', 'G');
        Observer.Expect('literal case 3', '{11111111-1111-1111-1111-111111111111}');
        Observer.Expect('literal case 3 log', 'G');
        Observer.Expect('literal case 4', '{22222222-2222-2222-2222-222222222222}');
        Observer.Expect('literal case 4 log', 'G');
        Observer.Expect('literal case 5|text', 'Index out of bounds.');
        Observer.Expect('literal case 5|code', 'IndexOutOfBounds');
        Observer.Expect('literal case 5 log', 'G');
        Observer.Verify();
    end;

    [Test]
    procedure Index_Grid()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        I: Integer;
        J: Integer;
    begin
        P.Seed();
        for I := 0 to 3 do
            for J := 0 to 4 do
                if (I in [0, 3]) or (J in [0, 4]) then begin
                    ClearLastError();
                    if TryReadGrid(P, I, J) then
                        Observer.Observe('grid ' + Format(I) + ',' + Format(J), ResultInt)
                    else
                        Observer.ObserveError('grid ' + Format(I) + ',' + Format(J));
                end;
        Observer.Expect('grid 0,0|text', 'Index out of bounds.');
        Observer.Expect('grid 0,0|code', 'IndexOutOfBounds');
        Observer.Expect('grid 0,1|text', 'Index out of bounds.');
        Observer.Expect('grid 0,1|code', 'IndexOutOfBounds');
        Observer.Expect('grid 0,2|text', 'Index out of bounds.');
        Observer.Expect('grid 0,2|code', 'IndexOutOfBounds');
        Observer.Expect('grid 0,3|text', 'Index out of bounds.');
        Observer.Expect('grid 0,3|code', 'IndexOutOfBounds');
        Observer.Expect('grid 0,4|text', 'Index out of bounds.');
        Observer.Expect('grid 0,4|code', 'IndexOutOfBounds');
        Observer.Expect('grid 1,0|text', 'Index out of bounds.');
        Observer.Expect('grid 1,0|code', 'IndexOutOfBounds');
        Observer.Expect('grid 1,4|text', 'Index out of bounds.');
        Observer.Expect('grid 1,4|code', 'IndexOutOfBounds');
        Observer.Expect('grid 2,0|text', 'Index out of bounds.');
        Observer.Expect('grid 2,0|code', 'IndexOutOfBounds');
        Observer.Expect('grid 2,4|text', 'Index out of bounds.');
        Observer.Expect('grid 2,4|code', 'IndexOutOfBounds');
        Observer.Expect('grid 3,0|text', 'Index out of bounds.');
        Observer.Expect('grid 3,0|code', 'IndexOutOfBounds');
        Observer.Expect('grid 3,1|text', 'Index out of bounds.');
        Observer.Expect('grid 3,1|code', 'IndexOutOfBounds');
        Observer.Expect('grid 3,2|text', 'Index out of bounds.');
        Observer.Expect('grid 3,2|code', 'IndexOutOfBounds');
        Observer.Expect('grid 3,3|text', 'Index out of bounds.');
        Observer.Expect('grid 3,3|code', 'IndexOutOfBounds');
        Observer.Expect('grid 3,4|text', 'Index out of bounds.');
        Observer.Expect('grid 3,4|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    local procedure Cell(Observer: Codeunit "Probe Observer"; Name: Text; Value: Text; var Provider: Codeunit "COL RetArr Provider")
    begin
        Observer.Observe(Name, Value + '|' + Provider.TakeLog());
    end;

    local procedure ByValue(P: Codeunit "COL RetArr Provider"): Integer
    begin
        exit(P.GetInts()[2]);
    end;

    local procedure ByVar(var P: Codeunit "COL RetArr Provider"): Integer
    begin
        exit(P.GetInts()[2]);
    end;

    local procedure ByValueGuid(P: Codeunit "COL RetArr Provider"): Text
    begin
        exit(Format(P.GetGuids()[1]));
    end;

    local procedure ByVarGuid(var P: Codeunit "COL RetArr Provider"): Text
    begin
        exit(Format(P.GetGuids()[1]));
    end;

    local procedure Twice(Value: Integer): Integer
    begin
        exit(Value * 2);
    end;

    local procedure LoopSum(P: Codeunit "COL RetArr Provider"): Text
    var
        I: Integer;
        Sum: Integer;
    begin
        for I := 1 to 3 do
            Sum += P.GetInts()[I];
        exit(Format(Sum));
    end;

    [TryFunction]
    local procedure TryReadInt(P: Codeunit "COL RetArr Provider"; I: Integer)
    begin
        ResultInt := Format(P.GetInts()[I]);
    end;

    [TryFunction]
    local procedure TryReadLocalInt(var A: array[3] of Integer; I: Integer)
    begin
        ResultInt := Format(A[I]);
    end;

    [TryFunction]
    local procedure TryReadGuid(P: Codeunit "COL RetArr Provider"; I: Integer)
    begin
        ResultGuid := Format(P.GetGuids()[I]);
    end;

    [TryFunction]
    local procedure TryReadLocalGuid(var A: array[2] of Guid; I: Integer)
    begin
        ResultGuid := Format(A[I]);
    end;

    [TryFunction]
    local procedure TryReadGrid(P: Codeunit "COL RetArr Provider"; I: Integer; J: Integer)
    begin
        ResultInt := Format(P.GetGrid()[I, J]);
    end;

    [TryFunction]
    local procedure TryLiteralInt(P: Codeunit "COL RetArr Provider"; Which: Integer)
    begin
        case Which of
            1:
                ResultInt := Format(P.GetInts()[-1]);
            2:
                ResultInt := Format(P.GetInts()[0]);
            3:
                ResultInt := Format(P.GetInts()[1]);
            4:
                ResultInt := Format(P.GetInts()[3]);
            5:
                ResultInt := Format(P.GetInts()[4]);
        end;
    end;

    [TryFunction]
    local procedure TryLiteralGuid(P: Codeunit "COL RetArr Provider"; Which: Integer)
    begin
        case Which of
            1:
                ResultGuid := Format(P.GetGuids()[-1]);
            2:
                ResultGuid := Format(P.GetGuids()[0]);
            3:
                ResultGuid := Format(P.GetGuids()[1]);
            4:
                ResultGuid := Format(P.GetGuids()[2]);
            5:
                ResultGuid := Format(P.GetGuids()[3]);
        end;
    end;
}

// local object: the tests of this probe
codeunit 86004 "COL RetArr Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ResultInt: Text;

    [Test]
    procedure Writes_ExitGlobal()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
    begin
        P.Seed();
        P.GetInts()[2] := 5;
        Observer.Observe('assign', Format(P.GetInts()[2]));
        P.Seed();
        P.SetSeven(P.GetInts()[2]);
        Observer.Observe('var parameter', Format(P.GetInts()[2]));
        P.Seed();
        Clear(P.GetInts()[2]);
        Observer.Observe('clear', Format(P.GetInts()[2]));
        Observer.Observe('log', P.TakeLog());
        Observer.Expect('assign', '5');
        Observer.Expect('var parameter', '77');
        Observer.Expect('clear', '0');
        Observer.Expect('log', 'GG');
        Observer.Verify();
    end;

    [Test]
    procedure Writes_NamedResult()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
    begin
        P.Seed();
        P.GetNamedInts()[2] := 5;
        Observer.Observe('assign', Format(P.GetInts()[2]));
        P.Seed();
        P.SetSeven(P.GetNamedInts()[2]);
        Observer.Observe('var parameter', Format(P.GetInts()[2]));
        P.Seed();
        Clear(P.GetNamedInts()[2]);
        Observer.Observe('clear', Format(P.GetInts()[2]));
        Observer.Observe('log', P.TakeLog());
        Observer.Expect('assign', '20');
        Observer.Expect('var parameter', '20');
        Observer.Expect('clear', '20');
        Observer.Expect('log', 'RG');
        Observer.Verify();
    end;

    [Test]
    procedure Grid_Rows()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        I: Integer;
    begin
        P.Seed();
        Observer.Observe('row 2 element 3', Format(P.GetGrid()[2][3]));
        Observer.Observe('row 1 element 2', Format(P.GetGrid()[1][2]));
        Observer.Observe('row length', Format(ArrayLen(P.GetGrid()[2])));
        for I := 1 to 5 do begin
            ClearLastError();
            if TryGridRow(P, I) then
                Observer.Observe('row case ' + Format(I), ResultInt)
            else
                Observer.ObserveError('row case ' + Format(I));
        end;
        Observer.Expect('row 2 element 3', '23');
        Observer.Expect('row 1 element 2', '12');
        Observer.Expect('row length', '3');
        Observer.Expect('row case 1|text', 'Index out of bounds.');
        Observer.Expect('row case 1|code', 'IndexOutOfBounds');
        Observer.Expect('row case 2|text', 'Index out of bounds.');
        Observer.Expect('row case 2|code', 'IndexOutOfBounds');
        Observer.Expect('row case 3|text', 'Index out of bounds.');
        Observer.Expect('row case 3|code', 'IndexOutOfBounds');
        Observer.Expect('row case 4|text', 'Index out of bounds.');
        Observer.Expect('row case 4|code', 'IndexOutOfBounds');
        Observer.Expect('row case 5|text', 'Index out of bounds.');
        Observer.Expect('row case 5|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure Index_Conversions()
    var
        Observer: Codeunit "Probe Observer";
        P: Codeunit "COL RetArr Provider";
        I: Integer;
    begin
        P.Seed();
        for I := 1 to 5 do begin
            ClearLastError();
            if TryConverted(P, I) then
                Observer.Observe('case ' + Format(I), ResultInt)
            else begin
                Observer.Observe('case ' + Format(I) + ' code', GetLastErrorCode());
                Observer.Observe('case ' + Format(I) + ' text is the index error', Format(GetLastErrorText() = 'Index out of bounds.'));
                ClearLastError();
            end;
        end;
        Observer.Expect('case 1 code', 'IndexOutOfBounds');
        Observer.Expect('case 1 text is the index error', 'Yes');
        Observer.Expect('case 2 code', 'IndexOutOfBounds');
        Observer.Expect('case 2 text is the index error', 'Yes');
        Observer.Expect('case 3 code', 'ConversionCast');
        Observer.Expect('case 3 text is the index error', 'No');
        Observer.Expect('case 4 code', 'ConversionCast');
        Observer.Expect('case 4 text is the index error', 'No');
        Observer.Expect('case 5 code', 'ConversionCast');
        Observer.Expect('case 5 text is the index error', 'No');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryGridRow(P: Codeunit "COL RetArr Provider"; Which: Integer)
    begin
        case Which of
            1:
                ResultInt := Format(P.GetGrid()[3][1]);
            2:
                ResultInt := Format(P.GetGrid()[2][4]);
            3:
                ResultInt := Format(P.GetGrid()[0][1]);
            4:
                ResultInt := Format(P.GetGrid()[2][0]);
            5:
                ResultInt := Format(P.GetGrid()[3][4]);
        end;
    end;

    [TryFunction]
    local procedure TryConverted(P: Codeunit "COL RetArr Provider"; Which: Integer)
    var
        D: Decimal;
    begin
        D := 2.6;
        case Which of
            1:
                ResultInt := Format(P.GetInts()['2']);
            2:
                ResultInt := Format(P.GetInts()['a']);
            3:
                ResultInt := Format(P.GetInts()[1.5]);
            4:
                ResultInt := Format(P.GetInts()[2.4]);
            5:
                ResultInt := Format(P.GetInts()[D]);
        end;
    end;
}
