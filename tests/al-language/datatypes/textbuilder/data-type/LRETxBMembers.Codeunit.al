// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/textbuilder/textbuilder-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against al-runner issue 10653 (array of TextBuilder). The members of a TextBuilder called on different
//   elements of one array (Append, AppendLine, Insert, Replace, Remove, Length, ToText, Capacity, MaxCapacity, Clear), a loop that
//   appends to every element, and a TextBuilder variable next to the array.
// Measured on: BC 27.5, 28.5, 29.0 (same result on all three, no version guard).

codeunit 55705 "LRE TxB Members"
{
    Subtype = Test;

    [Test]
    procedure Members_ThroughOtherElements()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of TextBuilder;
    begin
        B[1].Append('abc');
        Observer.Observe('len1', Format(B[1].Length()));
        Observer.Observe('len2', Format(B[2].Length()));
        B[2].AppendLine('d');
        Observer.Observe('text3', B[3].ToText());
        B[3].Insert(1, 'x');
        Observer.Observe('text1', B[1].ToText());
        Observer.Observe('slice2', B[2].ToText(1, 2));
        B[2].Replace('a', 'z');
        Observer.Observe('text3b', B[3].ToText());
        B[3].Remove(1, 1);
        Observer.Observe('len1b', Format(B[1].Length()));
        Observer.Observe('text2b', B[2].ToText());
        Observer.Expect('len1', '3');
        Observer.Expect('len2', '3');
        Observer.Expect('text3', 'abcd\r\n');
        Observer.Expect('text1', 'xabcd\r\n');
        Observer.Expect('slice2', 'xa');
        Observer.Expect('text3b', 'xzbcd\r\n');
        Observer.Expect('len1b', '6');
        Observer.Expect('text2b', 'zbcd\r\n');
        Observer.Verify();
    end;

    [Test]
    procedure Capacity_ThroughOtherElements()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of TextBuilder;
        Y: TextBuilder;
    begin
        Observer.Observe('cap1', Format(B[1].Capacity()));
        Observer.Observe('max1', Format(B[1].MaxCapacity()));
        B[1].Capacity(1000);
        Observer.Observe('cap1b', Format(B[1].Capacity()));
        Observer.Observe('cap2b', Format(B[2].Capacity()));
        Observer.Observe('capYb', Format(Y.Capacity()));
        Observer.Expect('cap1', '16');
        Observer.Expect('max1', '2147483647');
        Observer.Expect('cap1b', '1000');
        Observer.Expect('cap2b', '1000');
        Observer.Expect('capYb', '16');
        Observer.Verify();
    end;

    [Test]
    procedure Clear_Member_ThroughOtherElement()
    var
        Observer: Codeunit "Probe Observer";
        B: array[3] of TextBuilder;
    begin
        B[1].Append('abc');
        B[2].Clear();
        Observer.Observe('t1', B[1].ToText());
        Observer.Observe('t3', B[3].ToText());
        B[3].Append('q');
        B[1].Clear();
        Observer.Observe('u2', B[2].ToText());
        Observer.Expect('t1', '');
        Observer.Expect('t3', '');
        Observer.Expect('u2', '');
        Observer.Verify();
    end;

    [Test]
    procedure Loop_AppendEveryElement()
    var
        Observer: Codeunit "Probe Observer";
        B: array[4] of TextBuilder;
        i: Integer;
    begin
        for i := 1 to 4 do
            B[i].Append('page');
        for i := 1 to 4 do
            Observer.Observe('t' + Format(i), B[i].ToText());
        for i := 1 to 4 do
            B[i].Clear();
        for i := 1 to 4 do
            Observer.Observe('c' + Format(i), B[i].ToText());
        Observer.Expect('t1', 'pagepagepagepage');
        Observer.Expect('t2', 'pagepagepagepage');
        Observer.Expect('t3', 'pagepagepagepage');
        Observer.Expect('t4', 'pagepagepagepage');
        Observer.Expect('c1', '');
        Observer.Expect('c2', '');
        Observer.Expect('c3', '');
        Observer.Expect('c4', '');
        Observer.Verify();
    end;

    [Test]
    procedure Loop_ClearThenAppendEveryElement()
    var
        Observer: Codeunit "Probe Observer";
        B: array[4] of TextBuilder;
        i: Integer;
    begin
        for i := 1 to 4 do begin
            Clear(B[i]);
            B[i].Append(Format(i));
        end;
        for i := 1 to 4 do
            Observer.Observe('t' + Format(i), B[i].ToText());
        Observer.Expect('t1', '1234');
        Observer.Expect('t2', '1234');
        Observer.Expect('t3', '1234');
        Observer.Expect('t4', '1234');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_NextToArray()
    var
        Observer: Codeunit "Probe Observer";
        B: array[2] of TextBuilder;
        Y: TextBuilder;
        Z: TextBuilder;
    begin
        Y.Append('y');
        B[1].Append('b');
        Observer.Observe('y', Y.ToText());
        Observer.Observe('b2', B[2].ToText());
        Z := B[1];
        Z.Append('z');
        Observer.Observe('b1', B[1].ToText());
        Observer.Observe('b2b', B[2].ToText());
        Observer.Observe('z', Z.ToText());
        Observer.Expect('y', 'y');
        Observer.Expect('b2', 'b');
        Observer.Expect('b1', 'bz');
        Observer.Expect('b2b', 'bz');
        Observer.Expect('z', 'bz');
        Observer.Verify();
    end;

    [Test]
    procedure TwoCodeunitInstances_LocalArrays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('first', AppendAndReadOther());
        Observer.Observe('second', AppendAndReadOther());
        Observer.Expect('first', '');
        Observer.Expect('second', '');
        Observer.Verify();
    end;

    local procedure AppendAndReadOther(): Text
    var
        L: array[2] of TextBuilder;
        Seen: Text;
    begin
        Seen := L[2].ToText();
        L[1].Append('k');
        exit(Seen);
    end;
}
