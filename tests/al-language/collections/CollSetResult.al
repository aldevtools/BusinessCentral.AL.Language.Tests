// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dictionary/dictionary-set-tkey-tvalue-tvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10181: the Boolean result of Dictionary.Set(Key, Value, var OldValue), List.Set(Index, Value[, var OldValue]) and
//        List.GetRange(Index, Count, var Result). The side effects of the statement forms are in P107Collections.al and ListErrors.al.
// Facts: Dictionary.Set with OldValue returns true when the key was present (also when the value is the same, and for a Code key given
//        in other case) and false when the key was added; the result can be assigned, formatted, tested with if, and returned through exit.
//        List.Set (both forms) and List.GetRange with a var Result return true in range. When the result is used, an index or count out of
//        range does NOT raise: the call returns false, leaves OldValue and Result unchanged, and sets GetLastErrorText/GetLastErrorCode to the
//        error the statement form raises. The statement form still raises. GetRange of no items at Count + 1 returns true; at Count + 2 it
//        returns false (statement form: Argument error).
// BC versions: 27, 28, 29

codeunit 77756 "LT Coll Set Result"
{
    Subtype = Test;

    var
        Store: Dictionary of [Text, Text];

    [Test]
    procedure DictionarySetOld_Result_TextInteger()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Text, Integer];
        Old: Integer;
        Replaced: Boolean;
    begin
        Old := 99;
        Replaced := D.Set('a', 1, Old);
        O.Observe('absent result', Format(Replaced));
        O.Observe('absent old', Format(Old));
        Replaced := D.Set('a', 2, Old);
        O.Observe('present result', Format(Replaced));
        O.Observe('present old', Format(Old));
        Replaced := D.Set('a', 2, Old);
        O.Observe('same value result', Format(Replaced));
        O.Observe('same value old', Format(Old));
        Old := 7;
        Replaced := D.Set('b', 0, Old);
        O.Observe('second key result', Format(Replaced));
        O.Observe('second key old', Format(Old));
        D.Remove('a');
        Old := 5;
        Replaced := D.Set('a', 3, Old);
        O.Observe('after remove result', Format(Replaced));
        O.Observe('after remove old', Format(Old));
        O.Observe('count', Format(D.Count()));
        O.Observe('direct format absent', Format(D.Set('c', 1, Old)));
        O.Observe('direct format present', Format(D.Set('c', 1, Old)));
        O.Expect('absent result', 'No');
        O.Expect('absent old', '99');
        O.Expect('present result', 'Yes');
        O.Expect('present old', '1');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', '2');
        O.Expect('second key result', 'No');
        O.Expect('second key old', '7');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', '5');
        O.Expect('count', '2');
        O.Expect('direct format absent', 'No');
        O.Expect('direct format present', 'Yes');
        O.Verify();
    end;



    [Test]
    procedure DictionarySetOld_Result_IntegerText()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Integer, Text];
        Old: Text;
    begin
        Old := 'untouched';
        O.Observe('absent result', Format(D.Set(1, 'x', Old)));
        O.Observe('absent old', Old);
        O.Observe('present result', Format(D.Set(1, 'y', Old)));
        O.Observe('present old', Old);
        O.Observe('empty value result', Format(D.Set(1, '', Old)));
        O.Observe('empty value old', Old);
        O.Observe('from empty result', Format(D.Set(1, 'z', Old)));
        O.Observe('from empty old', '[' + Old + ']');
        if D.Set(2, 'w', Old) then
            O.Observe('if absent', 'then')
        else
            O.Observe('if absent', 'else');
        if D.Set(2, 'v', Old) then
            O.Observe('if present', 'then')
        else
            O.Observe('if present', 'else');
        O.Expect('absent result', 'No');
        O.Expect('absent old', 'untouched');
        O.Expect('present result', 'Yes');
        O.Expect('present old', 'x');
        O.Expect('empty value result', 'Yes');
        O.Expect('empty value old', 'y');
        O.Expect('from empty result', 'Yes');
        O.Expect('from empty old', '[]');
        O.Expect('if absent', 'else');
        O.Expect('if present', 'then');
        O.Verify();
    end;



    [Test]
    procedure DictionarySetOld_Result_CodeKey()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Code[10], Decimal];
        Old: Decimal;
    begin
        O.Observe('absent result', Format(D.Set('abc', 1.5, Old)));
        O.Observe('upper same key result', Format(D.Set('ABC', 2.5, Old)));
        O.Observe('upper same key old', Format(Old));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('upper same key result', 'Yes');
        O.Expect('upper same key old', '1.5');
        O.Expect('count', '1');
        O.Verify();
    end;



    [Test]
    procedure DictionarySetOld_Result_ThroughExit()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Store);
        O.Observe('exit absent', Format(StoreValue('k', 'v1')));
        O.Observe('exit present', Format(StoreValue('k', 'v2')));
        StoreValue('k', 'v3');
        O.Observe('discarded call value', Store.Get('k'));
        O.Observe('negated present', Format(not StoreValue('k', 'v4')));
        O.Expect('exit absent', 'No');
        O.Expect('exit present', 'Yes');
        O.Expect('discarded call value', 'v3');
        O.Expect('negated present', 'No');
        O.Verify();
    end;



    local procedure StoreValue(KeyName: Text; Value: Text): Boolean
    var
        Old: Text;
    begin
        exit(Store.Set(KeyName, Value, Old));
    end;

    [Test]
    procedure ListSetOld_Result()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        Old: Text;
        Ok: Boolean;
    begin
        L.Add('a');
        L.Add('b');
        Old := 'untouched';
        Ok := L.Set(2, 'B', Old);
        O.Observe('in range result', Format(Ok));
        O.Observe('in range old', Old);
        Ok := L.Set(1, 'a', Old);
        O.Observe('same value result', Format(Ok));
        O.Observe('same value old', Old);
        O.Observe('direct format', Format(L.Set(1, 'x', Old)));
        O.Observe('direct old', Old);
        Old := 'keep';
        ClearLastError();
        Ok := L.Set(0, 'z', Old);
        O.Observe('index zero result', Format(Ok));
        O.Observe('index zero old', Old);
        O.ObserveError('index zero last error');
        Ok := L.Set(3, 'z', Old);
        O.Observe('index past result', Format(Ok));
        O.Observe('index past old', Old);
        O.ObserveError('index past last error');
        Ok := L.Set(-1, 'z', Old);
        O.Observe('index negative result', Format(Ok));
        if L.Set(5, 'z', Old) then
            O.Observe('if past', 'then')
        else
            O.Observe('if past', 'else');
        O.Observe('direct format past', Format(L.Set(9, 'z', Old)));
        O.Observe('values', L.Get(1) + ',' + L.Get(2));
        O.Observe('count', Format(L.Count()));
        O.Expect('in range result', 'Yes');
        O.Expect('in range old', 'b');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', 'a');
        O.Expect('direct format', 'Yes');
        O.Expect('direct old', 'a');
        O.Expect('index zero result', 'No');
        O.Expect('index zero old', 'keep');
        O.Expect('index zero last error|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('index zero last error|code', 'ArgumentOutOfRange');
        O.Expect('index past result', 'No');
        O.Expect('index past old', 'keep');
        O.Expect('index past last error|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('index past last error|code', 'ArgumentOutOfRange');
        O.Expect('index negative result', 'No');
        O.Expect('if past', 'else');
        O.Expect('direct format past', 'No');
        O.Expect('values', 'x,B');
        O.Expect('count', '2');
        O.Verify();
    end;



    [Test]
    procedure ListSetOld_Result_Integer()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        Old: Integer;
    begin
        L.Add(1);
        Old := -5;
        O.Observe('result', Format(L.Set(1, 2, Old)));
        O.Observe('old', Format(Old));
        if L.Set(1, 3, Old) then
            O.Observe('if', 'then')
        else
            O.Observe('if', 'else');
        O.Observe('old2', Format(Old));
        O.Expect('result', 'Yes');
        O.Expect('old', '1');
        O.Expect('if', 'then');
        O.Expect('old2', '2');
        O.Verify();
    end;



    [Test]
    procedure ListSet_TwoArgs_Result()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        Ok: Boolean;
    begin
        L.Add('a');
        Ok := L.Set(1, 'b');
        O.Observe('in range result', Format(Ok));
        O.Observe('same value result', Format(L.Set(1, 'b')));
        ClearLastError();
        Ok := L.Set(2, 'c');
        O.Observe('index past result', Format(Ok));
        O.ObserveError('index past last error');
        Ok := L.Set(0, 'c');
        O.Observe('index zero result', Format(Ok));
        Ok := L.Set(-1, 'c');
        O.Observe('index negative result', Format(Ok));
        O.Observe('value', L.Get(1));
        O.Observe('count', Format(L.Count()));
        asserterror L.Set(2, 'c');
        O.ObserveError('statement index past');
        O.Expect('in range result', 'Yes');
        O.Expect('same value result', 'Yes');
        O.Expect('index past result', 'No');
        O.Expect('index past last error|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('index past last error|code', 'ArgumentOutOfRange');
        O.Expect('index zero result', 'No');
        O.Expect('index negative result', 'No');
        O.Expect('value', 'b');
        O.Expect('count', '1');
        O.Expect('statement index past|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('statement index past|code', 'ArgumentOutOfRange');
        O.Verify();
    end;



    [Test]
    procedure ListGetRangeVar_Result()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        R: List of [Integer];
        Ok: Boolean;
        i: Integer;
    begin
        for i := 1 to 5 do
            L.Add(i * 10);
        R.Add(777);
        Ok := L.GetRange(2, 3, R);
        O.Observe('in range result', Format(Ok));
        O.Observe('in range count', Format(R.Count()));
        O.Observe('zero count result', Format(L.GetRange(1, 0, R)));
        O.Observe('zero count count', Format(R.Count()));
        O.Observe('whole result', Format(L.GetRange(1, 5, R)));
        O.Observe('last result', Format(L.GetRange(5, 1, R)));
        Ok := L.GetRange(6, 0, R);
        O.Observe('past end zero count result', Format(Ok));
        O.Observe('past end zero count count', Format(R.Count()));
        R.Add(888);
        ClearLastError();
        Ok := L.GetRange(0, 1, R);
        O.Observe('index zero result', Format(Ok));
        O.Observe('index zero result list count', Format(R.Count()));
        O.ObserveError('index zero last error');
        Ok := L.GetRange(6, 1, R);
        O.Observe('index past result', Format(Ok));
        O.Observe('index past result list count', Format(R.Count()));
        Ok := L.GetRange(4, 3, R);
        O.Observe('count past result', Format(Ok));
        O.Observe('count past result list count', Format(R.Count()));
        Ok := L.GetRange(1, -1, R);
        O.Observe('negative count result', Format(Ok));
        Ok := L.GetRange(7, 0, R);
        O.Observe('index count+2 zero result', Format(Ok));
        if L.GetRange(9, 1, R) then
            O.Observe('if past', 'then')
        else
            O.Observe('if past', 'else');
        O.Observe('result list count at end', Format(R.Count()));
        O.Expect('in range result', 'Yes');
        O.Expect('in range count', '3');
        O.Expect('zero count result', 'Yes');
        O.Expect('zero count count', '0');
        O.Expect('whole result', 'Yes');
        O.Expect('last result', 'Yes');
        O.Expect('past end zero count result', 'Yes');
        O.Expect('past end zero count count', '0');
        O.Expect('index zero result', 'No');
        O.Expect('index zero result list count', '1');
        O.Expect('index zero last error|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('index zero last error|code', 'ArgumentOutOfRange');
        O.Expect('index past result', 'No');
        O.Expect('index past result list count', '1');
        O.Expect('count past result', 'No');
        O.Expect('count past result list count', '1');
        O.Expect('negative count result', 'No');
        O.Expect('index count+2 zero result', 'No');
        O.Expect('if past', 'else');
        O.Expect('result list count at end', '1');
        O.Verify();
    end;



    [Test]
    procedure ListGetRangeVar_Result_PastEndNoItems()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        R: List of [Text];
        Empty: List of [Text];
    begin
        L.Add('a');
        L.Add('b');
        R.Add('keep');
        O.Observe('index count+1 zero result', Format(L.GetRange(3, 0, R)));
        O.Observe('index count+1 zero count', Format(R.Count()));
        R.Add('keep');
        asserterror L.GetRange(4, 0, R);
        O.ObserveError('index count+2 zero');
        O.Observe('index count+2 zero count', Format(R.Count()));
        O.Observe('empty source 1,0 result', Format(Empty.GetRange(1, 0, R)));
        O.Observe('self result', Format(L.GetRange(2, 1, L)));
        O.Observe('self count', Format(L.Count()));
        O.Expect('index count+1 zero result', 'Yes');
        O.Expect('index count+1 zero count', '0');
        O.Expect('index count+2 zero|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('index count+2 zero|code', 'Argument');
        O.Expect('index count+2 zero count', '1');
        O.Expect('empty source 1,0 result', 'Yes');
        O.Expect('self result', 'Yes');
        O.Expect('self count', '1');
        O.Verify();
    end;


}
