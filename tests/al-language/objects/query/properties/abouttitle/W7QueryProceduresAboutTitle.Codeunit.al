// Batch 7 probes: query variables, OnBeforeOpen with statements, DataAccessIntent, AboutTitle and AboutText on a query. Observe only.
codeunit 56494 "W7 Query Procedures AboutTitle"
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

    [Test]
    procedure QueryProperties_AboutTitleAndAboutText_RowsAreTheSame()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "W7 Q About";
        Result: Text;
    begin
        SeedFour();
        Q.Open();
        while Q.Read() do
            Result += Format(Q.Entry) + ':' + Q.Txt + ' ';
        Q.Close();
        Observer.Observe('rows', Result);
        Observer.Expect('rows', '1:T1 2:T2 3:T3 4:T4 ');
        Observer.Verify();
    end;
}
