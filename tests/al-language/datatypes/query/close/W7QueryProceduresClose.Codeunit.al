// Batch 7 probes: query variables, OnBeforeOpen with statements, DataAccessIntent, AboutTitle and AboutText on a query. Observe only.
codeunit 56493 "W7 Query Procedures Close"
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

    local procedure Drain(var Q: Query "W7 Q Vars"): Text
    var
        Result: Text;
    begin
        while Q.Read() do
            Result += Format(Q.Entry) + ',';
        exit(Result);
    end;

    [Test]
    procedure QueryVariables_AcrossOpenAndClose()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "W7 Q Vars";
    begin
        SeedFour();
        Observer.Observe('bump before open', Format(Q.Bump()));
        Q.Open();
        Observer.Observe('bump while open', Format(Q.Bump()));
        Observer.Observe('rows', Drain(Q));
        Q.Close();
        Observer.Observe('bump after close', Format(Q.Bump()));
        Q.Open();
        Observer.Observe('bump after second open', Format(Q.Bump()));
        Q.Close();
        Observer.Observe('runs of OnBeforeOpen', Format(Q.Runs()));
        Observer.Expect('bump before open', '1');
        Observer.Expect('bump while open', '2');
        Observer.Expect('rows', '1,2,3,4,');
        Observer.Expect('bump after close', '3');
        Observer.Expect('bump after second open', '4');
        Observer.Expect('runs of OnBeforeOpen', '2');
        Observer.Verify();
    end;
}
