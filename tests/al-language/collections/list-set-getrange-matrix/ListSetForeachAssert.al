// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-set-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10206, runner pull request 10209. Readings are identical on 27.5, 28.5 and 29.0.
// Facts: asserterror around List.Set at index 0, -1, Count+1 and Count+4 (also with OldValue) inside a foreach over the same list and over another
//        list: every one raises ArgumentOutOfRange, the loop goes on for all iterations, the list keeps its items, and Set at 1 and Add after the loop work.
// BC versions: 27, 28, 29

codeunit 77792 "LT Coll Set Foreach Assert"
{
    Subtype = Test;

    local procedure FillInteger(var L: List of [Integer]; n: Integer)
    var
        i: Integer;
    begin
        Clear(L);
        for i := 1 to n do
            L.Add(i * 10);
    end;

    local procedure JoinInteger(L: List of [Integer]): Text
    var
        v: Integer;
        s: Text;
    begin
        foreach v in L do
            s += Format(v) + ',';
        exit(s);
    end;

    [Test]
    procedure ListSet_AssertError_Integer_N1_SameList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        B: List of [Integer];
        x: Integer;
        Old: Integer;
        it: Integer;
    begin
        FillInteger(L, 1);
        FillInteger(B, 1);
        foreach x in L do begin
            it += 1;
            asserterror L.Set(0, 99);
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 99);
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(1 + 1, 99);
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(1 + 4, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinInteger(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 99);
        O.Observe('set after loop', JoinInteger(L));
        L.Add(99);
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '1');
        O.Expect('list', '10,');
        O.Expect('count', '1');
        O.Expect('set after loop', '99,');
        O.Expect('add after loop', '2');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Integer_N1_OtherList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        B: List of [Integer];
        x: Integer;
        Old: Integer;
        it: Integer;
    begin
        FillInteger(L, 1);
        FillInteger(B, 1);
        foreach x in B do begin
            it += 1;
            asserterror L.Set(0, 99);
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 99);
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(1 + 1, 99);
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(1 + 4, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinInteger(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 99);
        O.Observe('set after loop', JoinInteger(L));
        L.Add(99);
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '1');
        O.Expect('list', '10,');
        O.Expect('count', '1');
        O.Expect('set after loop', '99,');
        O.Expect('add after loop', '2');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Integer_N2_SameList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        B: List of [Integer];
        x: Integer;
        Old: Integer;
        it: Integer;
    begin
        FillInteger(L, 2);
        FillInteger(B, 2);
        foreach x in L do begin
            it += 1;
            asserterror L.Set(0, 99);
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 99);
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(2 + 1, 99);
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(2 + 4, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinInteger(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 99);
        O.Observe('set after loop', JoinInteger(L));
        L.Add(99);
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '2');
        O.Expect('list', '10,20,');
        O.Expect('count', '2');
        O.Expect('set after loop', '99,20,');
        O.Expect('add after loop', '3');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Integer_N2_OtherList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        B: List of [Integer];
        x: Integer;
        Old: Integer;
        it: Integer;
    begin
        FillInteger(L, 2);
        FillInteger(B, 2);
        foreach x in B do begin
            it += 1;
            asserterror L.Set(0, 99);
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 99);
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(2 + 1, 99);
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(2 + 4, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinInteger(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 99);
        O.Observe('set after loop', JoinInteger(L));
        L.Add(99);
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '2');
        O.Expect('list', '10,20,');
        O.Expect('count', '2');
        O.Expect('set after loop', '99,20,');
        O.Expect('add after loop', '3');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Integer_N4_SameList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        B: List of [Integer];
        x: Integer;
        Old: Integer;
        it: Integer;
    begin
        FillInteger(L, 4);
        FillInteger(B, 4);
        foreach x in L do begin
            it += 1;
            asserterror L.Set(0, 99);
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 99);
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(4 + 1, 99);
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(4 + 4, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinInteger(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 99);
        O.Observe('set after loop', JoinInteger(L));
        L.Add(99);
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '4');
        O.Expect('list', '10,20,30,40,');
        O.Expect('count', '4');
        O.Expect('set after loop', '99,20,30,40,');
        O.Expect('add after loop', '5');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Integer_N4_OtherList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        B: List of [Integer];
        x: Integer;
        Old: Integer;
        it: Integer;
    begin
        FillInteger(L, 4);
        FillInteger(B, 4);
        foreach x in B do begin
            it += 1;
            asserterror L.Set(0, 99);
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 99);
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(4 + 1, 99);
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(4 + 4, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 99, Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinInteger(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 99);
        O.Observe('set after loop', JoinInteger(L));
        L.Add(99);
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '4');
        O.Expect('list', '10,20,30,40,');
        O.Expect('count', '4');
        O.Expect('set after loop', '99,20,30,40,');
        O.Expect('add after loop', '5');
        O.Verify();
    end;



    local procedure FillText(var L: List of [Text]; n: Integer)
    var
        i: Integer;
    begin
        Clear(L);
        for i := 1 to n do
            L.Add('v' + Format(i));
    end;

    local procedure JoinText(L: List of [Text]): Text
    var
        v: Text;
        s: Text;
    begin
        foreach v in L do
            s += Format(v) + ',';
        exit(s);
    end;

    [Test]
    procedure ListSet_AssertError_Text_N1_SameList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        B: List of [Text];
        x: Text;
        Old: Text;
        it: Integer;
    begin
        FillText(L, 1);
        FillText(B, 1);
        foreach x in L do begin
            it += 1;
            asserterror L.Set(0, 'new');
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(1 + 1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(1 + 4, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinText(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 'new');
        O.Observe('set after loop', JoinText(L));
        L.Add('new');
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '1');
        O.Expect('list', 'v1,');
        O.Expect('count', '1');
        O.Expect('set after loop', 'new,');
        O.Expect('add after loop', '2');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Text_N1_OtherList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        B: List of [Text];
        x: Text;
        Old: Text;
        it: Integer;
    begin
        FillText(L, 1);
        FillText(B, 1);
        foreach x in B do begin
            it += 1;
            asserterror L.Set(0, 'new');
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(1 + 1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(1 + 4, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinText(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 'new');
        O.Observe('set after loop', JoinText(L));
        L.Add('new');
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '1');
        O.Expect('list', 'v1,');
        O.Expect('count', '1');
        O.Expect('set after loop', 'new,');
        O.Expect('add after loop', '2');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Text_N2_SameList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        B: List of [Text];
        x: Text;
        Old: Text;
        it: Integer;
    begin
        FillText(L, 2);
        FillText(B, 2);
        foreach x in L do begin
            it += 1;
            asserterror L.Set(0, 'new');
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(2 + 1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(2 + 4, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinText(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 'new');
        O.Observe('set after loop', JoinText(L));
        L.Add('new');
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '2');
        O.Expect('list', 'v1,v2,');
        O.Expect('count', '2');
        O.Expect('set after loop', 'new,v2,');
        O.Expect('add after loop', '3');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Text_N2_OtherList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        B: List of [Text];
        x: Text;
        Old: Text;
        it: Integer;
    begin
        FillText(L, 2);
        FillText(B, 2);
        foreach x in B do begin
            it += 1;
            asserterror L.Set(0, 'new');
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(2 + 1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(2 + 4, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinText(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 'new');
        O.Observe('set after loop', JoinText(L));
        L.Add('new');
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '2');
        O.Expect('list', 'v1,v2,');
        O.Expect('count', '2');
        O.Expect('set after loop', 'new,v2,');
        O.Expect('add after loop', '3');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Text_N4_SameList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        B: List of [Text];
        x: Text;
        Old: Text;
        it: Integer;
    begin
        FillText(L, 4);
        FillText(B, 4);
        foreach x in L do begin
            it += 1;
            asserterror L.Set(0, 'new');
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(4 + 1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(4 + 4, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinText(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 'new');
        O.Observe('set after loop', JoinText(L));
        L.Add('new');
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '4');
        O.Expect('list', 'v1,v2,v3,v4,');
        O.Expect('count', '4');
        O.Expect('set after loop', 'new,v2,v3,v4,');
        O.Expect('add after loop', '5');
        O.Verify();
    end;



    [Test]
    procedure ListSet_AssertError_Text_N4_OtherList()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        B: List of [Text];
        x: Text;
        Old: Text;
        it: Integer;
    begin
        FillText(L, 4);
        FillText(B, 4);
        foreach x in B do begin
            it += 1;
            asserterror L.Set(0, 'new');
            O.ObserveError('it' + Format(it) + ' Set(0)');
            asserterror L.Set(-1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(-1)');
            asserterror L.Set(4 + 1, 'new');
            O.ObserveError('it' + Format(it) + ' Set(Count+1)');
            asserterror L.Set(4 + 4, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(Count+4, Old)');
            asserterror L.Set(0, 'new', Old);
            O.ObserveError('it' + Format(it) + ' Set(0, Old)');
        end;
        O.Observe('iterations', Format(it));
        O.Observe('list', JoinText(L));
        O.Observe('count', Format(L.Count()));
        L.Set(1, 'new');
        O.Observe('set after loop', JoinText(L));
        L.Add('new');
        O.Observe('add after loop', Format(L.Count()));
        O.Expect('it1 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it1 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it1 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it2 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it2 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it3 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it3 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(0)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(0)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(-1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(-1)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(Count+1)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(Count+1)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(Count+4, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(Count+4, Old)|code', 'ArgumentOutOfRange');
        O.Expect('it4 Set(0, Old)|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('it4 Set(0, Old)|code', 'ArgumentOutOfRange');
        O.Expect('iterations', '4');
        O.Expect('list', 'v1,v2,v3,v4,');
        O.Expect('count', '4');
        O.Expect('set after loop', 'new,v2,v3,v4,');
        O.Expect('add after loop', '5');
        O.Verify();
    end;



}
