// Batch 7 probes: Query Open / SetRange / Read order, writes while a query is open, captions of aggregate columns, SaveAs output. Observe only.
codeunit 68511 "W7 Query Lifecycle"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure SeedFour()
    var
        Seed: Codeunit "W7 Q Seed";
    begin
        Seed.Clear();
        Seed.Row(1, 10, 'T1', 1, 'A');
        Seed.Row(2, 20, 'T2', 2, 'A');
        Seed.Row(3, 30, 'T3', 3, 'B');
        Seed.Row(4, 40, 'T4', 4, 'B');
    end;

    local procedure Drain(var Q: Query "W7 Q Plain"): Text
    var
        Result: Text;
    begin
        while Q.Read() do
            Result += Format(Q.Entry) + ',';
        exit(Result);
    end;

    [TryFunction]
    local procedure TrySetRange(var Q: Query "W7 Q Plain"; FromValue: Integer; ToValue: Integer)
    begin
        Q.SetRange(Entry, FromValue, ToValue);
    end;

    [Test]
    procedure WriteWhileANormalQueryIsOpen_InsertAfterFirstRead()
    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "W7 Q Seed";
        Q: Query "W7 Q Plain";
    begin
        SeedFour();
        Q.Open();
        Observer.Observe('read 1', Format(Q.Read()));
        Seed.Row(10, 100, 'T10', 10, 'C');
        Observer.Observe('rows after inserting entry 10', Drain(Q));
        Q.Close();
        Observer.Expect('read 1', 'Yes');
        Observer.Expect('rows after inserting entry 10', '2,3,4,10,');
        Observer.Verify();
    end;

    [Test]
    procedure WriteWhileANormalQueryIsOpen_InsertBetweenOpenAndFirstRead()
    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "W7 Q Seed";
        Q: Query "W7 Q Plain";
    begin
        SeedFour();
        Q.Open();
        Seed.Row(11, 110, 'T11', 11, 'C');
        Observer.Observe('rows after insert between open and first read', Drain(Q));
        Q.Close();
        Observer.Expect('rows after insert between open and first read', '1,2,3,4,11,');
        Observer.Verify();
    end;

    [Test]
    procedure WriteWhileANormalQueryIsOpen_DeleteAndModify()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W7 Q Row";
        Q: Query "W7 Q Plain";
    begin
        SeedFour();
        Q.Open();
        Observer.Observe('read 1', Format(Q.Read()));
        Row.Get(3);
        Row.Delete();
        Row.Get(4);
        Row.Txt := 'changed';
        Row.Modify();
        Observer.Observe('rows after delete of 3 and modify of 4', Drain(Q));
        Q.Close();
        Observer.Expect('read 1', 'Yes');
        Observer.Expect('rows after delete of 3 and modify of 4', '2,4,');
        Observer.Verify();
    end;

    [Test]
    procedure WriteWhileAnAggregatedQueryIsOpen_InsertAfterFirstRead()
    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "W7 Q Seed";
        Q: Query "W7 Q Aggregates";
    begin
        SeedFour();
        Q.Open();
        Observer.Observe('read', Format(Q.Read()));
        Observer.Observe('count', Format(Q.Cnt));
        Seed.Row(10, 100, 'T10', 10, 'C');
        Observer.Observe('read again', Format(Q.Read()));
        Q.Close();
        Q.Open();
        Observer.Observe('read after reopen', Format(Q.Read()));
        Observer.Observe('count after reopen', Format(Q.Cnt));
        Observer.Observe('sum int after reopen', Format(Q.SumInt));
        Q.Close();
        Observer.Expect('read', 'Yes');
        Observer.Expect('count', '4');
        Observer.Expect('read again', 'No');
        Observer.Expect('read after reopen', 'Yes');
        Observer.Expect('count after reopen', '5');
        Observer.Expect('sum int after reopen', '200');
        Observer.Verify();
    end;

    [Test]
    procedure WriteWhileAnAggregatedQueryIsOpen_InsertBetweenOpenAndFirstRead()
    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "W7 Q Seed";
        Q: Query "W7 Q Aggregates";
    begin
        SeedFour();
        Q.Open();
        Seed.Row(11, 110, 'T11', 11, 'C');
        Observer.Observe('read after insert between open and read', Format(Q.Read()));
        Observer.Observe('count then', Format(Q.Cnt));
        Q.Close();
        Observer.Expect('read after insert between open and read', 'Yes');
        Observer.Expect('count then', '5');
        Observer.Verify();
    end;
}
