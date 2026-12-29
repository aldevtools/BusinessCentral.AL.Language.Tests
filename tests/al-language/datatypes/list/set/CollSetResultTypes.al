// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-set-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10181: the item-type axis of CollSetResult.al. List.Set(Index, Value), List.Set(Index, Value, var OldValue) and
//        List.GetRange(Index, Count, var Result) with the result used, and Dictionary.Set(Key, Value, var OldValue), for List and Dictionary
//        of Text, Integer, Decimal, BigInteger, Guid, Boolean, Date, Code[10], Char and an enum without a record.
// Facts: the item type changes no answer. For every type BC gives the same result, the same last error code and text and the same side
//        effects. Set (both forms): in range true, the item is replaced and OldValue is the item that was there; at Count + 1, at Count + 5,
//        at 0, at -1 and on an empty list it returns false, leaves the list and OldValue unchanged and sets GetLastErrorCode to
//        ArgumentOutOfRange (text "An invalid argument was passed to a 'List' data type method."). The statement forms raise that error.
//        GetRange: (1, 1), (1, Count) and (Count + 1, 0) are true and replace Result; (0, 1) and (1, -1) are false with ArgumentOutOfRange;
//        (Count + 1, 1), (Count, 2) and (Count + 2, 0) are false with the code Argument; Result keeps its items when the result is false. On an
//        empty list (1, 0) is true with an empty Result, (2, 0) and (1, 1) are false with Argument and (0, 0) is false with ArgumentOutOfRange.
//        Dictionary.Set with OldValue: true for a present key (also for the same value), false for a new key, OldValue unchanged for a new key.
//        The two-argument Dictionary.Set has no result and replaces or adds. CollSetResult.al holds the Text and Integer lists in detail.
// BC versions: 27, 28, 29

enum 77760 "LT CSR Color"
{
    value(0; Red) { }
    value(1; Green) { }
    value(2; Blue) { }
}

codeunit 77758 "LT Coll Set Types List"
{
    Subtype = Test;

    local procedure GuidOf(N: Integer): Guid
    var
        G: Guid;
    begin
        Evaluate(G, '{00000000-0000-0000-0000-00000000000' + Format(N) + '}');
        exit(G);
    end;

    local procedure ChOf(N: Integer): Char
    begin
        exit(N);
    end;

    // Error code and text of the last error, then clears it.
    local procedure Err(): Text
    var
        R: Text;
    begin
        R := GetLastErrorCode() + '|' + GetLastErrorText();
        ClearLastError();
        exit(R);
    end;


    [Test]
    procedure ListSet_Indices_Text()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        B: Boolean;
    begin
        L.Add('a');
        ClearLastError();
        B := L.Set(1, 'b');
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, 'c');
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, 'c');
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, 'c');
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, 'c');
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', 'b');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', 'b');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_Text()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        Old: Text;
        B: Boolean;
    begin
        L.Add('a');
        Old := 'c';
        ClearLastError();
        B := L.Set(1, 'b', Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := 'c';
        B := L.Set(3, 'a', Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := 'c';
        B := L.Set(5, 'a', Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := 'c';
        B := L.Set(0, 'a', Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := 'c';
        B := L.Set(-1, 'a', Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', 'a');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', 'c');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', 'c');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', 'c');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', 'c');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', 'b');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_Text()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        R: List of [Text];
        B: Boolean;
    begin
        L.Add('a');
        L.Add('b');
        R.Add('c');
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add('c');
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add('c');
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add('c');
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add('c');
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add('c');
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add('c');
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add('c');
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_Text()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        R: List of [Text];
        Old: Text;
        B: Boolean;
    begin
        B := L.Set(1, 'a');
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := 'c';
        B := L.Set(1, 'a', Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, 'a');
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := 'c';
        B := L.Set(0, 'a', Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, 'a');
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := 'c';
        B := L.Set(2, 'a', Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add('c');
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add('c');
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add('c');
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add('c');
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', 'c');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', 'c');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', 'c');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_Text()
    var
        O: Codeunit "Probe Observer";
        L: List of [Text];
        R: List of [Text];
        Old: Text;
    begin
        L.Add('a');
        asserterror L.Set(5, 'b');
        O.ObserveError('set i5');
        asserterror L.Set(0, 'b');
        O.ObserveError('set i0');
        asserterror L.Set(5, 'b', Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;


    [Test]
    procedure ListSet_Indices_Integer()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        B: Boolean;
    begin
        L.Add(1);
        ClearLastError();
        B := L.Set(1, 2);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, 3);
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, 3);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, 3);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, 3);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', '2');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', '2');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_Integer()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        Old: Integer;
        B: Boolean;
    begin
        L.Add(1);
        Old := 3;
        ClearLastError();
        B := L.Set(1, 2, Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := 3;
        B := L.Set(3, 1, Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := 3;
        B := L.Set(5, 1, Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := 3;
        B := L.Set(0, 1, Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := 3;
        B := L.Set(-1, 1, Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', '1');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', '3');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', '3');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', '3');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', '3');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', '2');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_Integer()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        R: List of [Integer];
        B: Boolean;
    begin
        L.Add(1);
        L.Add(2);
        R.Add(3);
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add(3);
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add(3);
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add(3);
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add(3);
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add(3);
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add(3);
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add(3);
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_Integer()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        R: List of [Integer];
        Old: Integer;
        B: Boolean;
    begin
        B := L.Set(1, 1);
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := 3;
        B := L.Set(1, 1, Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, 1);
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := 3;
        B := L.Set(0, 1, Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, 1);
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := 3;
        B := L.Set(2, 1, Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add(3);
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add(3);
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add(3);
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add(3);
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', '3');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', '3');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', '3');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_Integer()
    var
        O: Codeunit "Probe Observer";
        L: List of [Integer];
        R: List of [Integer];
        Old: Integer;
    begin
        L.Add(1);
        asserterror L.Set(5, 2);
        O.ObserveError('set i5');
        asserterror L.Set(0, 2);
        O.ObserveError('set i0');
        asserterror L.Set(5, 2, Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;


    [Test]
    procedure ListSet_Indices_Decimal()
    var
        O: Codeunit "Probe Observer";
        L: List of [Decimal];
        B: Boolean;
    begin
        L.Add(1.5);
        ClearLastError();
        B := L.Set(1, 2.5);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, 3.5);
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, 3.5);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, 3.5);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, 3.5);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', '2.5');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', '2.5');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_Decimal()
    var
        O: Codeunit "Probe Observer";
        L: List of [Decimal];
        Old: Decimal;
        B: Boolean;
    begin
        L.Add(1.5);
        Old := 3.5;
        ClearLastError();
        B := L.Set(1, 2.5, Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := 3.5;
        B := L.Set(3, 1.5, Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := 3.5;
        B := L.Set(5, 1.5, Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := 3.5;
        B := L.Set(0, 1.5, Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := 3.5;
        B := L.Set(-1, 1.5, Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', '1.5');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', '3.5');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', '3.5');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', '3.5');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', '3.5');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', '2.5');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_Decimal()
    var
        O: Codeunit "Probe Observer";
        L: List of [Decimal];
        R: List of [Decimal];
        B: Boolean;
    begin
        L.Add(1.5);
        L.Add(2.5);
        R.Add(3.5);
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add(3.5);
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add(3.5);
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add(3.5);
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add(3.5);
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add(3.5);
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add(3.5);
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add(3.5);
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_Decimal()
    var
        O: Codeunit "Probe Observer";
        L: List of [Decimal];
        R: List of [Decimal];
        Old: Decimal;
        B: Boolean;
    begin
        B := L.Set(1, 1.5);
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := 3.5;
        B := L.Set(1, 1.5, Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, 1.5);
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := 3.5;
        B := L.Set(0, 1.5, Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, 1.5);
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := 3.5;
        B := L.Set(2, 1.5, Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add(3.5);
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add(3.5);
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add(3.5);
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add(3.5);
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', '3.5');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', '3.5');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', '3.5');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_Decimal()
    var
        O: Codeunit "Probe Observer";
        L: List of [Decimal];
        R: List of [Decimal];
        Old: Decimal;
    begin
        L.Add(1.5);
        asserterror L.Set(5, 2.5);
        O.ObserveError('set i5');
        asserterror L.Set(0, 2.5);
        O.ObserveError('set i0');
        asserterror L.Set(5, 2.5, Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;


    [Test]
    procedure ListSet_Indices_BigInteger()
    var
        O: Codeunit "Probe Observer";
        L: List of [BigInteger];
        B: Boolean;
    begin
        L.Add(11);
        ClearLastError();
        B := L.Set(1, 12);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, 13);
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, 13);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, 13);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, 13);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', '12');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', '12');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_BigInteger()
    var
        O: Codeunit "Probe Observer";
        L: List of [BigInteger];
        Old: BigInteger;
        B: Boolean;
    begin
        L.Add(11);
        Old := 13;
        ClearLastError();
        B := L.Set(1, 12, Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := 13;
        B := L.Set(3, 11, Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := 13;
        B := L.Set(5, 11, Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := 13;
        B := L.Set(0, 11, Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := 13;
        B := L.Set(-1, 11, Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', '11');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', '13');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', '13');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', '13');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', '13');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', '12');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_BigInteger()
    var
        O: Codeunit "Probe Observer";
        L: List of [BigInteger];
        R: List of [BigInteger];
        B: Boolean;
    begin
        L.Add(11);
        L.Add(12);
        R.Add(13);
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add(13);
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add(13);
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add(13);
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add(13);
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add(13);
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add(13);
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add(13);
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_BigInteger()
    var
        O: Codeunit "Probe Observer";
        L: List of [BigInteger];
        R: List of [BigInteger];
        Old: BigInteger;
        B: Boolean;
    begin
        B := L.Set(1, 11);
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := 13;
        B := L.Set(1, 11, Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, 11);
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := 13;
        B := L.Set(0, 11, Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, 11);
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := 13;
        B := L.Set(2, 11, Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add(13);
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add(13);
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add(13);
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add(13);
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', '13');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', '13');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', '13');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_BigInteger()
    var
        O: Codeunit "Probe Observer";
        L: List of [BigInteger];
        R: List of [BigInteger];
        Old: BigInteger;
    begin
        L.Add(11);
        asserterror L.Set(5, 12);
        O.ObserveError('set i5');
        asserterror L.Set(0, 12);
        O.ObserveError('set i0');
        asserterror L.Set(5, 12, Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;


    [Test]
    procedure ListSet_Indices_Guid()
    var
        O: Codeunit "Probe Observer";
        L: List of [Guid];
        B: Boolean;
    begin
        L.Add(GuidOf(1));
        ClearLastError();
        B := L.Set(1, GuidOf(2));
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, GuidOf(3));
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, GuidOf(3));
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, GuidOf(3));
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, GuidOf(3));
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', '{00000000-0000-0000-0000-000000000002}');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', '{00000000-0000-0000-0000-000000000002}');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_Guid()
    var
        O: Codeunit "Probe Observer";
        L: List of [Guid];
        Old: Guid;
        B: Boolean;
    begin
        L.Add(GuidOf(1));
        Old := GuidOf(3);
        ClearLastError();
        B := L.Set(1, GuidOf(2), Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := GuidOf(3);
        B := L.Set(3, GuidOf(1), Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := GuidOf(3);
        B := L.Set(5, GuidOf(1), Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := GuidOf(3);
        B := L.Set(0, GuidOf(1), Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := GuidOf(3);
        B := L.Set(-1, GuidOf(1), Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', '{00000000-0000-0000-0000-000000000001}');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', '{00000000-0000-0000-0000-000000000002}');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_Guid()
    var
        O: Codeunit "Probe Observer";
        L: List of [Guid];
        R: List of [Guid];
        B: Boolean;
    begin
        L.Add(GuidOf(1));
        L.Add(GuidOf(2));
        R.Add(GuidOf(3));
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_Guid()
    var
        O: Codeunit "Probe Observer";
        L: List of [Guid];
        R: List of [Guid];
        Old: Guid;
        B: Boolean;
    begin
        B := L.Set(1, GuidOf(1));
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := GuidOf(3);
        B := L.Set(1, GuidOf(1), Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, GuidOf(1));
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := GuidOf(3);
        B := L.Set(0, GuidOf(1), Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, GuidOf(1));
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := GuidOf(3);
        B := L.Set(2, GuidOf(1), Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add(GuidOf(3));
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add(GuidOf(3));
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_Guid()
    var
        O: Codeunit "Probe Observer";
        L: List of [Guid];
        R: List of [Guid];
        Old: Guid;
    begin
        L.Add(GuidOf(1));
        asserterror L.Set(5, GuidOf(2));
        O.ObserveError('set i5');
        asserterror L.Set(0, GuidOf(2));
        O.ObserveError('set i0');
        asserterror L.Set(5, GuidOf(2), Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;


    [Test]
    procedure ListSet_Indices_Boolean()
    var
        O: Codeunit "Probe Observer";
        L: List of [Boolean];
        B: Boolean;
    begin
        L.Add(false);
        ClearLastError();
        B := L.Set(1, true);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, true);
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, true);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, true);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, true);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', 'Yes');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_Boolean()
    var
        O: Codeunit "Probe Observer";
        L: List of [Boolean];
        Old: Boolean;
        B: Boolean;
    begin
        L.Add(false);
        Old := true;
        ClearLastError();
        B := L.Set(1, true, Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := true;
        B := L.Set(3, false, Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := true;
        B := L.Set(5, false, Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := true;
        B := L.Set(0, false, Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := true;
        B := L.Set(-1, false, Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', 'No');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', 'Yes');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', 'Yes');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', 'Yes');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', 'Yes');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', 'Yes');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_Boolean()
    var
        O: Codeunit "Probe Observer";
        L: List of [Boolean];
        R: List of [Boolean];
        B: Boolean;
    begin
        L.Add(false);
        L.Add(true);
        R.Add(true);
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add(true);
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add(true);
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add(true);
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add(true);
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add(true);
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add(true);
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add(true);
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_Boolean()
    var
        O: Codeunit "Probe Observer";
        L: List of [Boolean];
        R: List of [Boolean];
        Old: Boolean;
        B: Boolean;
    begin
        B := L.Set(1, false);
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := true;
        B := L.Set(1, false, Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, false);
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := true;
        B := L.Set(0, false, Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, false);
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := true;
        B := L.Set(2, false, Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add(true);
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add(true);
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add(true);
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add(true);
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', 'Yes');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', 'Yes');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', 'Yes');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_Boolean()
    var
        O: Codeunit "Probe Observer";
        L: List of [Boolean];
        R: List of [Boolean];
        Old: Boolean;
    begin
        L.Add(false);
        asserterror L.Set(5, true);
        O.ObserveError('set i5');
        asserterror L.Set(0, true);
        O.ObserveError('set i0');
        asserterror L.Set(5, true, Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;


    [Test]
    procedure ListSet_Indices_Date()
    var
        O: Codeunit "Probe Observer";
        L: List of [Date];
        B: Boolean;
    begin
        L.Add(DMY2Date(1, 1, 2026));
        ClearLastError();
        B := L.Set(1, DMY2Date(2, 1, 2026));
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, DMY2Date(3, 1, 2026));
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, DMY2Date(3, 1, 2026));
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, DMY2Date(3, 1, 2026));
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, DMY2Date(3, 1, 2026));
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', '01/02/26');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', '01/02/26');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_Date()
    var
        O: Codeunit "Probe Observer";
        L: List of [Date];
        Old: Date;
        B: Boolean;
    begin
        L.Add(DMY2Date(1, 1, 2026));
        Old := DMY2Date(3, 1, 2026);
        ClearLastError();
        B := L.Set(1, DMY2Date(2, 1, 2026), Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := DMY2Date(3, 1, 2026);
        B := L.Set(3, DMY2Date(1, 1, 2026), Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := DMY2Date(3, 1, 2026);
        B := L.Set(5, DMY2Date(1, 1, 2026), Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := DMY2Date(3, 1, 2026);
        B := L.Set(0, DMY2Date(1, 1, 2026), Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := DMY2Date(3, 1, 2026);
        B := L.Set(-1, DMY2Date(1, 1, 2026), Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', '01/01/26');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', '01/03/26');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', '01/03/26');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', '01/03/26');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', '01/03/26');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', '01/02/26');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_Date()
    var
        O: Codeunit "Probe Observer";
        L: List of [Date];
        R: List of [Date];
        B: Boolean;
    begin
        L.Add(DMY2Date(1, 1, 2026));
        L.Add(DMY2Date(2, 1, 2026));
        R.Add(DMY2Date(3, 1, 2026));
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_Date()
    var
        O: Codeunit "Probe Observer";
        L: List of [Date];
        R: List of [Date];
        Old: Date;
        B: Boolean;
    begin
        B := L.Set(1, DMY2Date(1, 1, 2026));
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := DMY2Date(3, 1, 2026);
        B := L.Set(1, DMY2Date(1, 1, 2026), Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, DMY2Date(1, 1, 2026));
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := DMY2Date(3, 1, 2026);
        B := L.Set(0, DMY2Date(1, 1, 2026), Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, DMY2Date(1, 1, 2026));
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := DMY2Date(3, 1, 2026);
        B := L.Set(2, DMY2Date(1, 1, 2026), Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add(DMY2Date(3, 1, 2026));
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add(DMY2Date(3, 1, 2026));
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', '01/03/26');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', '01/03/26');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', '01/03/26');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_Date()
    var
        O: Codeunit "Probe Observer";
        L: List of [Date];
        R: List of [Date];
        Old: Date;
    begin
        L.Add(DMY2Date(1, 1, 2026));
        asserterror L.Set(5, DMY2Date(2, 1, 2026));
        O.ObserveError('set i5');
        asserterror L.Set(0, DMY2Date(2, 1, 2026));
        O.ObserveError('set i0');
        asserterror L.Set(5, DMY2Date(2, 1, 2026), Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;


    [Test]
    procedure ListSet_Indices_Code()
    var
        O: Codeunit "Probe Observer";
        L: List of [Code[10]];
        B: Boolean;
    begin
        L.Add('A');
        ClearLastError();
        B := L.Set(1, 'B');
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, 'C');
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, 'C');
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, 'C');
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, 'C');
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', 'B');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', 'B');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_Code()
    var
        O: Codeunit "Probe Observer";
        L: List of [Code[10]];
        Old: Code[10];
        B: Boolean;
    begin
        L.Add('A');
        Old := 'C';
        ClearLastError();
        B := L.Set(1, 'B', Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := 'C';
        B := L.Set(3, 'A', Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := 'C';
        B := L.Set(5, 'A', Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := 'C';
        B := L.Set(0, 'A', Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := 'C';
        B := L.Set(-1, 'A', Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', 'A');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', 'C');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', 'C');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', 'C');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', 'C');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', 'B');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_Code()
    var
        O: Codeunit "Probe Observer";
        L: List of [Code[10]];
        R: List of [Code[10]];
        B: Boolean;
    begin
        L.Add('A');
        L.Add('B');
        R.Add('C');
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add('C');
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add('C');
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add('C');
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add('C');
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add('C');
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add('C');
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add('C');
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_Code()
    var
        O: Codeunit "Probe Observer";
        L: List of [Code[10]];
        R: List of [Code[10]];
        Old: Code[10];
        B: Boolean;
    begin
        B := L.Set(1, 'A');
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := 'C';
        B := L.Set(1, 'A', Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, 'A');
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := 'C';
        B := L.Set(0, 'A', Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, 'A');
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := 'C';
        B := L.Set(2, 'A', Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add('C');
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add('C');
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add('C');
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add('C');
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', 'C');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', 'C');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', 'C');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_Code()
    var
        O: Codeunit "Probe Observer";
        L: List of [Code[10]];
        R: List of [Code[10]];
        Old: Code[10];
    begin
        L.Add('A');
        asserterror L.Set(5, 'B');
        O.ObserveError('set i5');
        asserterror L.Set(0, 'B');
        O.ObserveError('set i0');
        asserterror L.Set(5, 'B', Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;


    [Test]
    procedure ListSet_Indices_Char()
    var
        O: Codeunit "Probe Observer";
        L: List of [Char];
        B: Boolean;
    begin
        L.Add(ChOf(65));
        ClearLastError();
        B := L.Set(1, ChOf(66));
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, ChOf(67));
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, ChOf(67));
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, ChOf(67));
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, ChOf(67));
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', 'B');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', 'B');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_Char()
    var
        O: Codeunit "Probe Observer";
        L: List of [Char];
        Old: Char;
        B: Boolean;
    begin
        L.Add(ChOf(65));
        Old := ChOf(67);
        ClearLastError();
        B := L.Set(1, ChOf(66), Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := ChOf(67);
        B := L.Set(3, ChOf(65), Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := ChOf(67);
        B := L.Set(5, ChOf(65), Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := ChOf(67);
        B := L.Set(0, ChOf(65), Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := ChOf(67);
        B := L.Set(-1, ChOf(65), Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', 'A');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', 'C');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', 'C');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', 'C');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', 'C');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', 'B');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_Char()
    var
        O: Codeunit "Probe Observer";
        L: List of [Char];
        R: List of [Char];
        B: Boolean;
    begin
        L.Add(ChOf(65));
        L.Add(ChOf(66));
        R.Add(ChOf(67));
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_Char()
    var
        O: Codeunit "Probe Observer";
        L: List of [Char];
        R: List of [Char];
        Old: Char;
        B: Boolean;
    begin
        B := L.Set(1, ChOf(65));
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := ChOf(67);
        B := L.Set(1, ChOf(65), Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, ChOf(65));
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := ChOf(67);
        B := L.Set(0, ChOf(65), Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, ChOf(65));
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := ChOf(67);
        B := L.Set(2, ChOf(65), Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add(ChOf(67));
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add(ChOf(67));
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', 'C');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', 'C');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', 'C');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_Char()
    var
        O: Codeunit "Probe Observer";
        L: List of [Char];
        R: List of [Char];
        Old: Char;
    begin
        L.Add(ChOf(65));
        asserterror L.Set(5, ChOf(66));
        O.ObserveError('set i5');
        asserterror L.Set(0, ChOf(66));
        O.ObserveError('set i0');
        asserterror L.Set(5, ChOf(66), Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;


    [Test]
    procedure ListSet_Indices_Enum()
    var
        O: Codeunit "Probe Observer";
        L: List of [Enum "LT CSR Color"];
        B: Boolean;
    begin
        L.Add("LT CSR Color"::Red);
        ClearLastError();
        B := L.Set(1, "LT CSR Color"::Green);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 item', Format(L.Get(1)));
        O.Observe('i1 error', Err());
        B := L.Set(2, "LT CSR Color"::Blue);
        O.Observe('i2 result', Format(B));
        O.Observe('i2 error', Err());
        O.Observe('i2 count', Format(L.Count()));
        B := L.Set(5, "LT CSR Color"::Blue);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 error', Err());
        O.Observe('i5 count', Format(L.Count()));
        B := L.Set(0, "LT CSR Color"::Blue);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 error', Err());
        O.Observe('i0 count', Format(L.Count()));
        B := L.Set(-1, "LT CSR Color"::Blue);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 error', Err());
        O.Observe('im1 count', Format(L.Count()));
        O.Observe('item after', Format(L.Get(1)));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 item', 'Green');
        O.Expect('i1 error', '|');
        O.Expect('i2 result', 'No');
        O.Expect('i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i2 count', '1');
        O.Expect('i5 result', 'No');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 count', '1');
        O.Expect('i0 result', 'No');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 count', '1');
        O.Expect('im1 result', 'No');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 count', '1');
        O.Expect('item after', 'Green');
        O.Verify();
    end;


    [Test]
    procedure ListSetOld_Indices_Enum()
    var
        O: Codeunit "Probe Observer";
        L: List of [Enum "LT CSR Color"];
        Old: Enum "LT CSR Color";
        B: Boolean;
    begin
        L.Add("LT CSR Color"::Red);
        Old := "LT CSR Color"::Blue;
        ClearLastError();
        B := L.Set(1, "LT CSR Color"::Green, Old);
        O.Observe('i1 result', Format(B));
        O.Observe('i1 old', Format(Old));
        O.Observe('i1 error', Err());
        Old := "LT CSR Color"::Blue;
        B := L.Set(3, "LT CSR Color"::Red, Old);
        O.Observe('i3 result', Format(B));
        O.Observe('i3 old', Format(Old));
        O.Observe('i3 error', Err());
        Old := "LT CSR Color"::Blue;
        B := L.Set(5, "LT CSR Color"::Red, Old);
        O.Observe('i5 result', Format(B));
        O.Observe('i5 old', Format(Old));
        O.Observe('i5 error', Err());
        Old := "LT CSR Color"::Blue;
        B := L.Set(0, "LT CSR Color"::Red, Old);
        O.Observe('i0 result', Format(B));
        O.Observe('i0 old', Format(Old));
        O.Observe('i0 error', Err());
        Old := "LT CSR Color"::Blue;
        B := L.Set(-1, "LT CSR Color"::Red, Old);
        O.Observe('im1 result', Format(B));
        O.Observe('im1 old', Format(Old));
        O.Observe('im1 error', Err());
        O.Observe('item after', Format(L.Get(1)));
        O.Observe('count after', Format(L.Count()));
        O.Expect('i1 result', 'Yes');
        O.Expect('i1 old', 'Red');
        O.Expect('i1 error', '|');
        O.Expect('i3 result', 'No');
        O.Expect('i3 old', 'Blue');
        O.Expect('i3 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i5 result', 'No');
        O.Expect('i5 old', 'Blue');
        O.Expect('i5 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('i0 result', 'No');
        O.Expect('i0 old', 'Blue');
        O.Expect('i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('im1 result', 'No');
        O.Expect('im1 old', 'Blue');
        O.Expect('im1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('item after', 'Green');
        O.Expect('count after', '1');
        O.Verify();
    end;


    [Test]
    procedure ListGetRangeVar_Indices_Enum()
    var
        O: Codeunit "Probe Observer";
        L: List of [Enum "LT CSR Color"];
        R: List of [Enum "LT CSR Color"];
        B: Boolean;
    begin
        L.Add("LT CSR Color"::Red);
        L.Add("LT CSR Color"::Green);
        R.Add("LT CSR Color"::Blue);
        ClearLastError();
        B := L.GetRange(1, 1, R);
        O.Observe('r1_1 result', Format(B));
        O.Observe('r1_1 count', Format(R.Count()));
        O.Observe('r1_1 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        ClearLastError();
        B := L.GetRange(1, 2, R);
        O.Observe('r1_2 result', Format(B));
        O.Observe('r1_2 count', Format(R.Count()));
        O.Observe('r1_2 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        ClearLastError();
        B := L.GetRange(0, 1, R);
        O.Observe('r0_1 result', Format(B));
        O.Observe('r0_1 count', Format(R.Count()));
        O.Observe('r0_1 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        ClearLastError();
        B := L.GetRange(3, 1, R);
        O.Observe('r3_1 result', Format(B));
        O.Observe('r3_1 count', Format(R.Count()));
        O.Observe('r3_1 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        ClearLastError();
        B := L.GetRange(2, 2, R);
        O.Observe('r2_2 result', Format(B));
        O.Observe('r2_2 count', Format(R.Count()));
        O.Observe('r2_2 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        ClearLastError();
        B := L.GetRange(1, -1, R);
        O.Observe('r1_m1 result', Format(B));
        O.Observe('r1_m1 count', Format(R.Count()));
        O.Observe('r1_m1 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        ClearLastError();
        B := L.GetRange(4, 0, R);
        O.Observe('r4_0 result', Format(B));
        O.Observe('r4_0 count', Format(R.Count()));
        O.Observe('r4_0 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        ClearLastError();
        B := L.GetRange(3, 0, R);
        O.Observe('r3_0 result', Format(B));
        O.Observe('r3_0 count', Format(R.Count()));
        O.Observe('r3_0 error', Err());
        Clear(R);
        O.Expect('r1_1 result', 'Yes');
        O.Expect('r1_1 count', '1');
        O.Expect('r1_1 error', '|');
        O.Expect('r1_2 result', 'Yes');
        O.Expect('r1_2 count', '2');
        O.Expect('r1_2 error', '|');
        O.Expect('r0_1 result', 'No');
        O.Expect('r0_1 count', '1');
        O.Expect('r0_1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_1 result', 'No');
        O.Expect('r3_1 count', '1');
        O.Expect('r3_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r2_2 result', 'No');
        O.Expect('r2_2 count', '1');
        O.Expect('r2_2 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r1_m1 result', 'No');
        O.Expect('r1_m1 count', '1');
        O.Expect('r1_m1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r4_0 result', 'No');
        O.Expect('r4_0 count', '1');
        O.Expect('r4_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('r3_0 result', 'Yes');
        O.Expect('r3_0 count', '0');
        O.Expect('r3_0 error', '|');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Empty_Enum()
    var
        O: Codeunit "Probe Observer";
        L: List of [Enum "LT CSR Color"];
        R: List of [Enum "LT CSR Color"];
        Old: Enum "LT CSR Color";
        B: Boolean;
    begin
        B := L.Set(1, "LT CSR Color"::Red);
        O.Observe('set i1 result', Format(B));
        O.Observe('set i1 error', Err());
        Old := "LT CSR Color"::Blue;
        B := L.Set(1, "LT CSR Color"::Red, Old);
        O.Observe('setold i1 result', Format(B));
        O.Observe('setold i1 old', Format(Old));
        O.Observe('setold i1 error', Err());
        B := L.Set(0, "LT CSR Color"::Red);
        O.Observe('set i0 result', Format(B));
        O.Observe('set i0 error', Err());
        Old := "LT CSR Color"::Blue;
        B := L.Set(0, "LT CSR Color"::Red, Old);
        O.Observe('setold i0 result', Format(B));
        O.Observe('setold i0 old', Format(Old));
        O.Observe('setold i0 error', Err());
        B := L.Set(2, "LT CSR Color"::Red);
        O.Observe('set i2 result', Format(B));
        O.Observe('set i2 error', Err());
        Old := "LT CSR Color"::Blue;
        B := L.Set(2, "LT CSR Color"::Red, Old);
        O.Observe('setold i2 result', Format(B));
        O.Observe('setold i2 old', Format(Old));
        O.Observe('setold i2 error', Err());
        R.Add("LT CSR Color"::Blue);
        B := L.GetRange(1, 0, R);
        O.Observe('range 1_0 result', Format(B));
        O.Observe('range 1_0 count', Format(R.Count()));
        O.Observe('range 1_0 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        B := L.GetRange(2, 0, R);
        O.Observe('range 2_0 result', Format(B));
        O.Observe('range 2_0 count', Format(R.Count()));
        O.Observe('range 2_0 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        B := L.GetRange(1, 1, R);
        O.Observe('range 1_1 result', Format(B));
        O.Observe('range 1_1 count', Format(R.Count()));
        O.Observe('range 1_1 error', Err());
        Clear(R);
        R.Add("LT CSR Color"::Blue);
        B := L.GetRange(0, 0, R);
        O.Observe('range 0_0 result', Format(B));
        O.Observe('range 0_0 count', Format(R.Count()));
        O.Observe('range 0_0 error', Err());
        Clear(R);
        O.Observe('count', Format(L.Count()));
        O.Expect('set i1 result', 'No');
        O.Expect('set i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i1 result', 'No');
        O.Expect('setold i1 old', 'Blue');
        O.Expect('setold i1 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0 result', 'No');
        O.Expect('set i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i0 result', 'No');
        O.Expect('setold i0 old', 'Blue');
        O.Expect('setold i0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i2 result', 'No');
        O.Expect('set i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i2 result', 'No');
        O.Expect('setold i2 old', 'Blue');
        O.Expect('setold i2 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_0 result', 'Yes');
        O.Expect('range 1_0 count', '0');
        O.Expect('range 1_0 error', '|');
        O.Expect('range 2_0 result', 'No');
        O.Expect('range 2_0 count', '1');
        O.Expect('range 2_0 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 1_1 result', 'No');
        O.Expect('range 1_1 count', '1');
        O.Expect('range 1_1 error', 'Argument|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_0 result', 'No');
        O.Expect('range 0_0 count', '1');
        O.Expect('range 0_0 error', 'ArgumentOutOfRange|An invalid argument was passed to a ''List'' data type method.');
        O.Expect('count', '0');
        O.Verify();
    end;


    [Test]
    procedure ListSetGetRange_Statement_Enum()
    var
        O: Codeunit "Probe Observer";
        L: List of [Enum "LT CSR Color"];
        R: List of [Enum "LT CSR Color"];
        Old: Enum "LT CSR Color";
    begin
        L.Add("LT CSR Color"::Red);
        asserterror L.Set(5, "LT CSR Color"::Green);
        O.ObserveError('set i5');
        asserterror L.Set(0, "LT CSR Color"::Green);
        O.ObserveError('set i0');
        asserterror L.Set(5, "LT CSR Color"::Green, Old);
        O.ObserveError('setold i5');
        asserterror L.GetRange(3, 1, R);
        O.ObserveError('range 3_1');
        asserterror L.GetRange(0, 1, R);
        O.ObserveError('range 0_1');
        O.Expect('set i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i5|code', 'ArgumentOutOfRange');
        O.Expect('set i0|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('set i0|code', 'ArgumentOutOfRange');
        O.Expect('setold i5|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('setold i5|code', 'ArgumentOutOfRange');
        O.Expect('range 3_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 3_1|code', 'Argument');
        O.Expect('range 0_1|text', 'An invalid argument was passed to a ''List'' data type method.');
        O.Expect('range 0_1|code', 'ArgumentOutOfRange');
        O.Verify();
    end;

}


codeunit 77759 "LT Coll Set Types Dict"
{
    Subtype = Test;

    local procedure GuidOf(N: Integer): Guid
    var
        G: Guid;
    begin
        Evaluate(G, '{00000000-0000-0000-0000-00000000000' + Format(N) + '}');
        exit(G);
    end;

    local procedure ChOf(N: Integer): Char
    begin
        exit(N);
    end;


    [Test]
    procedure DictionarySetOld_Result_Text()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Text, Text];
        Old: Text;
        B: Boolean;
    begin
        Old := 'c';
        B := D.Set('a', 'a', Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set('a', 'b', Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set('a', 'b', Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := 'c';
        B := D.Set('b', 'a', Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove('a');
        Old := 'c';
        B := D.Set('a', 'a', Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set('a', 'b');
        O.Observe('two arg value', Format(D.Get('a')));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', 'c');
        O.Expect('present result', 'Yes');
        O.Expect('present old', 'a');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', 'b');
        O.Expect('second key result', 'No');
        O.Expect('second key old', 'c');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', 'c');
        O.Expect('two arg value', 'b');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_Integer()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Integer, Integer];
        Old: Integer;
        B: Boolean;
    begin
        Old := 3;
        B := D.Set(1, 1, Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(1, 2, Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(1, 2, Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := 3;
        B := D.Set(2, 1, Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(1);
        Old := 3;
        B := D.Set(1, 1, Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(1, 2);
        O.Observe('two arg value', Format(D.Get(1)));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', '3');
        O.Expect('present result', 'Yes');
        O.Expect('present old', '1');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', '2');
        O.Expect('second key result', 'No');
        O.Expect('second key old', '3');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', '3');
        O.Expect('two arg value', '2');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_Decimal()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Decimal, Decimal];
        Old: Decimal;
        B: Boolean;
    begin
        Old := 3.5;
        B := D.Set(1.5, 1.5, Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(1.5, 2.5, Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(1.5, 2.5, Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := 3.5;
        B := D.Set(2.5, 1.5, Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(1.5);
        Old := 3.5;
        B := D.Set(1.5, 1.5, Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(1.5, 2.5);
        O.Observe('two arg value', Format(D.Get(1.5)));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', '3.5');
        O.Expect('present result', 'Yes');
        O.Expect('present old', '1.5');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', '2.5');
        O.Expect('second key result', 'No');
        O.Expect('second key old', '3.5');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', '3.5');
        O.Expect('two arg value', '2.5');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_BigInteger()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [BigInteger, BigInteger];
        Old: BigInteger;
        B: Boolean;
    begin
        Old := 13;
        B := D.Set(11, 11, Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(11, 12, Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(11, 12, Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := 13;
        B := D.Set(12, 11, Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(11);
        Old := 13;
        B := D.Set(11, 11, Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(11, 12);
        O.Observe('two arg value', Format(D.Get(11)));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', '13');
        O.Expect('present result', 'Yes');
        O.Expect('present old', '11');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', '12');
        O.Expect('second key result', 'No');
        O.Expect('second key old', '13');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', '13');
        O.Expect('two arg value', '12');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_Guid()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Guid, Guid];
        Old: Guid;
        B: Boolean;
    begin
        Old := GuidOf(3);
        B := D.Set(GuidOf(1), GuidOf(1), Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(GuidOf(1), GuidOf(2), Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(GuidOf(1), GuidOf(2), Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := GuidOf(3);
        B := D.Set(GuidOf(2), GuidOf(1), Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(GuidOf(1));
        Old := GuidOf(3);
        B := D.Set(GuidOf(1), GuidOf(1), Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(GuidOf(1), GuidOf(2));
        O.Observe('two arg value', Format(D.Get(GuidOf(1))));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('present result', 'Yes');
        O.Expect('present old', '{00000000-0000-0000-0000-000000000001}');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', '{00000000-0000-0000-0000-000000000002}');
        O.Expect('second key result', 'No');
        O.Expect('second key old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('two arg value', '{00000000-0000-0000-0000-000000000002}');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_Boolean()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Boolean, Boolean];
        Old: Boolean;
        B: Boolean;
    begin
        Old := true;
        B := D.Set(false, false, Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(false, true, Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(false, true, Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := true;
        B := D.Set(true, false, Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(false);
        Old := true;
        B := D.Set(false, false, Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(false, true);
        O.Observe('two arg value', Format(D.Get(false)));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', 'Yes');
        O.Expect('present result', 'Yes');
        O.Expect('present old', 'No');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', 'Yes');
        O.Expect('second key result', 'No');
        O.Expect('second key old', 'Yes');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', 'Yes');
        O.Expect('two arg value', 'Yes');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_Date()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Date, Date];
        Old: Date;
        B: Boolean;
    begin
        Old := DMY2Date(3, 1, 2026);
        B := D.Set(DMY2Date(1, 1, 2026), DMY2Date(1, 1, 2026), Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(DMY2Date(1, 1, 2026), DMY2Date(2, 1, 2026), Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(DMY2Date(1, 1, 2026), DMY2Date(2, 1, 2026), Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := DMY2Date(3, 1, 2026);
        B := D.Set(DMY2Date(2, 1, 2026), DMY2Date(1, 1, 2026), Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(DMY2Date(1, 1, 2026));
        Old := DMY2Date(3, 1, 2026);
        B := D.Set(DMY2Date(1, 1, 2026), DMY2Date(1, 1, 2026), Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(DMY2Date(1, 1, 2026), DMY2Date(2, 1, 2026));
        O.Observe('two arg value', Format(D.Get(DMY2Date(1, 1, 2026))));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', '01/03/26');
        O.Expect('present result', 'Yes');
        O.Expect('present old', '01/01/26');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', '01/02/26');
        O.Expect('second key result', 'No');
        O.Expect('second key old', '01/03/26');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', '01/03/26');
        O.Expect('two arg value', '01/02/26');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_Code()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Code[10], Code[10]];
        Old: Code[10];
        B: Boolean;
    begin
        Old := 'C';
        B := D.Set('A', 'A', Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set('A', 'B', Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set('A', 'B', Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := 'C';
        B := D.Set('B', 'A', Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove('A');
        Old := 'C';
        B := D.Set('A', 'A', Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set('A', 'B');
        O.Observe('two arg value', Format(D.Get('A')));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', 'C');
        O.Expect('present result', 'Yes');
        O.Expect('present old', 'A');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', 'B');
        O.Expect('second key result', 'No');
        O.Expect('second key old', 'C');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', 'C');
        O.Expect('two arg value', 'B');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_Char()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Char, Char];
        Old: Char;
        B: Boolean;
    begin
        Old := ChOf(67);
        B := D.Set(ChOf(65), ChOf(65), Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(ChOf(65), ChOf(66), Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(ChOf(65), ChOf(66), Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := ChOf(67);
        B := D.Set(ChOf(66), ChOf(65), Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(ChOf(65));
        Old := ChOf(67);
        B := D.Set(ChOf(65), ChOf(65), Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(ChOf(65), ChOf(66));
        O.Observe('two arg value', Format(D.Get(ChOf(65))));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', 'C');
        O.Expect('present result', 'Yes');
        O.Expect('present old', 'A');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', 'B');
        O.Expect('second key result', 'No');
        O.Expect('second key old', 'C');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', 'C');
        O.Expect('two arg value', 'B');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_Enum()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Enum "LT CSR Color", Enum "LT CSR Color"];
        Old: Enum "LT CSR Color";
        B: Boolean;
    begin
        Old := "LT CSR Color"::Blue;
        B := D.Set("LT CSR Color"::Red, "LT CSR Color"::Red, Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set("LT CSR Color"::Red, "LT CSR Color"::Green, Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set("LT CSR Color"::Red, "LT CSR Color"::Green, Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := "LT CSR Color"::Blue;
        B := D.Set("LT CSR Color"::Green, "LT CSR Color"::Red, Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove("LT CSR Color"::Red);
        Old := "LT CSR Color"::Blue;
        B := D.Set("LT CSR Color"::Red, "LT CSR Color"::Red, Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set("LT CSR Color"::Red, "LT CSR Color"::Green);
        O.Observe('two arg value', Format(D.Get("LT CSR Color"::Red)));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', 'Blue');
        O.Expect('present result', 'Yes');
        O.Expect('present old', 'Red');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', 'Green');
        O.Expect('second key result', 'No');
        O.Expect('second key old', 'Blue');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', 'Blue');
        O.Expect('two arg value', 'Green');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_GuidKeyBooleanValue()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Guid, Boolean];
        Old: Boolean;
        B: Boolean;
    begin
        Old := true;
        B := D.Set(GuidOf(1), false, Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(GuidOf(1), true, Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(GuidOf(1), true, Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := true;
        B := D.Set(GuidOf(2), false, Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(GuidOf(1));
        Old := true;
        B := D.Set(GuidOf(1), false, Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(GuidOf(1), true);
        O.Observe('two arg value', Format(D.Get(GuidOf(1))));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', 'Yes');
        O.Expect('present result', 'Yes');
        O.Expect('present old', 'No');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', 'Yes');
        O.Expect('second key result', 'No');
        O.Expect('second key old', 'Yes');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', 'Yes');
        O.Expect('two arg value', 'Yes');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_BooleanKeyGuidValue()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Boolean, Guid];
        Old: Guid;
        B: Boolean;
    begin
        Old := GuidOf(3);
        B := D.Set(false, GuidOf(1), Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(false, GuidOf(2), Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(false, GuidOf(2), Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := GuidOf(3);
        B := D.Set(true, GuidOf(1), Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(false);
        Old := GuidOf(3);
        B := D.Set(false, GuidOf(1), Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(false, GuidOf(2));
        O.Observe('two arg value', Format(D.Get(false)));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('present result', 'Yes');
        O.Expect('present old', '{00000000-0000-0000-0000-000000000001}');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', '{00000000-0000-0000-0000-000000000002}');
        O.Expect('second key result', 'No');
        O.Expect('second key old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', '{00000000-0000-0000-0000-000000000003}');
        O.Expect('two arg value', '{00000000-0000-0000-0000-000000000002}');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_IntegerKeyEnumValue()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Integer, Enum "LT CSR Color"];
        Old: Enum "LT CSR Color";
        B: Boolean;
    begin
        Old := "LT CSR Color"::Blue;
        B := D.Set(1, "LT CSR Color"::Red, Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(1, "LT CSR Color"::Green, Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(1, "LT CSR Color"::Green, Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := "LT CSR Color"::Blue;
        B := D.Set(2, "LT CSR Color"::Red, Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(1);
        Old := "LT CSR Color"::Blue;
        B := D.Set(1, "LT CSR Color"::Red, Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(1, "LT CSR Color"::Green);
        O.Observe('two arg value', Format(D.Get(1)));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', 'Blue');
        O.Expect('present result', 'Yes');
        O.Expect('present old', 'Red');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', 'Green');
        O.Expect('second key result', 'No');
        O.Expect('second key old', 'Blue');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', 'Blue');
        O.Expect('two arg value', 'Green');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_EnumKeyDecimalValue()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Enum "LT CSR Color", Decimal];
        Old: Decimal;
        B: Boolean;
    begin
        Old := 3.5;
        B := D.Set("LT CSR Color"::Red, 1.5, Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set("LT CSR Color"::Red, 2.5, Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set("LT CSR Color"::Red, 2.5, Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := 3.5;
        B := D.Set("LT CSR Color"::Green, 1.5, Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove("LT CSR Color"::Red);
        Old := 3.5;
        B := D.Set("LT CSR Color"::Red, 1.5, Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set("LT CSR Color"::Red, 2.5);
        O.Observe('two arg value', Format(D.Get("LT CSR Color"::Red)));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', '3.5');
        O.Expect('present result', 'Yes');
        O.Expect('present old', '1.5');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', '2.5');
        O.Expect('second key result', 'No');
        O.Expect('second key old', '3.5');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', '3.5');
        O.Expect('two arg value', '2.5');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_DateKeyCodeValue()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Date, Code[10]];
        Old: Code[10];
        B: Boolean;
    begin
        Old := 'C';
        B := D.Set(DMY2Date(1, 1, 2026), 'A', Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set(DMY2Date(1, 1, 2026), 'B', Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set(DMY2Date(1, 1, 2026), 'B', Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := 'C';
        B := D.Set(DMY2Date(2, 1, 2026), 'A', Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove(DMY2Date(1, 1, 2026));
        Old := 'C';
        B := D.Set(DMY2Date(1, 1, 2026), 'A', Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set(DMY2Date(1, 1, 2026), 'B');
        O.Observe('two arg value', Format(D.Get(DMY2Date(1, 1, 2026))));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', 'C');
        O.Expect('present result', 'Yes');
        O.Expect('present old', 'A');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', 'B');
        O.Expect('second key result', 'No');
        O.Expect('second key old', 'C');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', 'C');
        O.Expect('two arg value', 'B');
        O.Expect('count', '2');
        O.Verify();
    end;


    [Test]
    procedure DictionarySetOld_Result_CodeKeyDateValue()
    var
        O: Codeunit "Probe Observer";
        D: Dictionary of [Code[10], Date];
        Old: Date;
        B: Boolean;
    begin
        Old := DMY2Date(3, 1, 2026);
        B := D.Set('A', DMY2Date(1, 1, 2026), Old);
        O.Observe('absent result', Format(B));
        O.Observe('absent old', Format(Old));
        B := D.Set('A', DMY2Date(2, 1, 2026), Old);
        O.Observe('present result', Format(B));
        O.Observe('present old', Format(Old));
        B := D.Set('A', DMY2Date(2, 1, 2026), Old);
        O.Observe('same value result', Format(B));
        O.Observe('same value old', Format(Old));
        Old := DMY2Date(3, 1, 2026);
        B := D.Set('B', DMY2Date(1, 1, 2026), Old);
        O.Observe('second key result', Format(B));
        O.Observe('second key old', Format(Old));
        D.Remove('A');
        Old := DMY2Date(3, 1, 2026);
        B := D.Set('A', DMY2Date(1, 1, 2026), Old);
        O.Observe('after remove result', Format(B));
        O.Observe('after remove old', Format(Old));
        D.Set('A', DMY2Date(2, 1, 2026));
        O.Observe('two arg value', Format(D.Get('A')));
        O.Observe('count', Format(D.Count()));
        O.Expect('absent result', 'No');
        O.Expect('absent old', '01/03/26');
        O.Expect('present result', 'Yes');
        O.Expect('present old', '01/01/26');
        O.Expect('same value result', 'Yes');
        O.Expect('same value old', '01/02/26');
        O.Expect('second key result', 'No');
        O.Expect('second key old', '01/03/26');
        O.Expect('after remove result', 'No');
        O.Expect('after remove old', '01/03/26');
        O.Expect('two arg value', '01/02/26');
        O.Expect('count', '2');
        O.Verify();
    end;

}
