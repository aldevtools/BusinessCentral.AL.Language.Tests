// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 70064/70065 (this file)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: error fixture tables
// BC versions: 29 (27 and 28 by CI)

table 70064 "LT ErT Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[50]) { }
        field(3; Amount; Decimal)
        {
            trigger OnValidate()
            begin
                if Amount = -1 then
                    Error('Amount %1 is not allowed', Amount);
                if Amount < -1 then
                    FieldError(Amount, 'must not be below -1');
            end;
        }
        field(4; Code; Code[10]) { }
        field(5; Small; Integer)
        {
            MinValue = 1;
            MaxValue = 10;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        if Name = 'FailInsert' then
            Error('Insert refused for %1', Id);
    end;

    trigger OnModify()
    begin
        if Name = 'FailModify' then
            Error('Modify refused for %1', Id);
    end;

    trigger OnDelete()
    begin
        if Name = 'FailDelete' then
            Error('Delete refused for %1', Id);
    end;
}

table 70065 "LT ErT Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Note; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 70066 "LT ErT Fixture Check"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TablesAreEmptyAfterDeleteAll()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT ErT Rec";
        Log: Record "LT ErT Log";
    begin
        Rec.DeleteAll();
        Log.DeleteAll();
        Observer.Observe('recCount', Format(Rec.Count()));
        Observer.Observe('logCount', Format(Log.Count()));
        Observer.Expect('recCount', '0');
        Observer.Expect('logCount', '0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    // ---- Writer UK (NP lane, 2026-10-29): LastUsedRowVersion and MinimumActiveRowVersion after an Insert followed by each kind of read or write,
    // inside the open write transaction and after Commit. Only relations to the previous value are asserted, never absolute values. ----

    local procedure UkStart(var Last0: BigInteger; var Min0: BigInteger)
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
    begin
        A.DeleteAll();
        B.DeleteAll();
        Commit();
        B.Id := 1;
        B.Insert();
        Commit();
        Last0 := LastUsedRowVersion();
        Min0 := MinimumActiveRowVersion();
    end;

    local procedure Relation(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    local procedure UkSnap(var Observer: Codeunit "Probe Observer"; Name: Text; var PrevLast: BigInteger; var PrevMin: BigInteger; Last0: BigInteger; Min0: BigInteger)
    var
        Last: BigInteger;
        Min: BigInteger;
    begin
        Last := LastUsedRowVersion();
        Min := MinimumActiveRowVersion();
        Observer.Observe(Name + ': last vs previous', Relation(Last, PrevLast));
        Observer.Observe(Name + ': min vs start', Relation(Min, Min0));
        Observer.Observe(Name + ': write transaction', Format(IsInWriteTransaction()));
        PrevLast := Last;
        PrevMin := Min;
    end;

    local procedure UK_DeleteAllWithoutInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        B: Record "LT UK Row B";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        B.DeleteAll();
        UkSnap(Observer, 'deleteall', PrevLast, PrevMin, Last0, Min0);
        Observer.Observe('count', Format(B.Count()));
        UkSnap(Observer, 'count', PrevLast, PrevMin, Last0, Min0);
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        Observer.Expect('deleteall: last vs previous', 'same');
        Observer.Expect('deleteall: min vs start', 'same');
        Observer.Expect('deleteall: write transaction', 'Yes');
        Observer.Expect('count', '0');
        Observer.Expect('count: last vs previous', 'same');
        Observer.Expect('count: min vs start', 'same');
        Observer.Expect('count: write transaction', 'Yes');
        Observer.Expect('commit: last vs previous', 'same');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure UK_DeleteAllWithoutInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_DeleteAllWithoutInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_DeleteAllWithoutInsert_Body(Observer);
        Observer.Verify();
    end;

    local procedure Ins(IdNo: Integer; G: Code[10]; V: Integer)
    var
        Row: Record "LT P160 QLive";
    begin
        Row.Init();
        Row.Id := IdNo;
        Row.Grp := G;
        Row.Val := V;
        Row.Insert();
    end;

    local procedure Seed()
    var
        Row: Record "LT P160 QLive";
    begin
        Row.DeleteAll();
        Ins(1, 'A', 1);
        Ins(2, 'A', 2);
        Ins(3, 'B', 10);
        Ins(4, 'C', 100);
    end;

    local procedure ReadRest(var Q: Query "LT P160 QLiveAgg"): Text
    var
        Result: Text;
    begin
        while Q.Read() do
            Result += Q.Grp + '=' + Format(Q.Cnt) + '/' + Format(Q.SumVal) + ' ';
        exit(Result);
    end;

    [Test]
    procedure Aggregated_DeleteAllBetweenReads()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P160 QLive";
        Q: Query "LT P160 QLiveAgg";
    begin
        Seed();
        Q.Open();
        Observer.Observe('first read', Format(Q.Read()));
        Row.DeleteAll();
        Observer.Observe('rest after DeleteAll', ReadRest(Q));
        Observer.Observe('read at end', Format(Q.Read()));
        Q.Close();
        Observer.Expect('first read', 'Yes');
        Observer.Expect('rest after DeleteAll', '');
        Observer.Expect('read at end', 'No');
        Observer.Verify();
    end;

    local procedure Start()
    var
        Cust: Record Customer;
    begin
        Cust.SetFilter("No.", 'XRM*');
        Cust.DeleteAll(false);
        Log.Reset();
        Log.SetSubs(true);
    end;

    local procedure SeedCust(No: Code[20]; Name: Text[100])
    var
        Cust: Record Customer;
    begin
        Cust.Init();
        Cust."No." := No;
        Cust.Name := Name;
        Cust.Insert(false);
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure ObserveStored(var Observer: Codeunit "Probe Observer")
    var
        Cust: Record Customer;
        Rows: Text;
    begin
        Cust.SetFilter("No.", 'XRM*');
        if Cust.FindSet() then
            repeat
                Rows += Log.Fmt(Cust."No.", Cust.Name, Cust."Invoice Disc. Code") + ';';
            until Cust.Next() = 0;
        Observer.Observe('stored', Rows);
    end;

    [Test]
    procedure DeleteAll_True_Customer_SetRange()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        SeedCust('XRM1', 'A');
        SeedCust('XRM2', 'B');
        Cust.SetRange("No.", 'XRM1', 'XRM2');
        Cust.DeleteAll(true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l3', 'S.BI r=XRM2/B/ rt=No rp=XRM2/B/');
        Observer.Expect('l4', 'S.AI r=XRM2/B/ rt=No rp=XRM2/B/');
        Observer.Expect('l5', 'S.BD r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l6', 'E.BD r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l7', 'E.D r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l8', 'E.AD r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l9', 'S.AD r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l10', 'S.BD r=XRM2/B/ rt=Yes rp=XRM2/B/');
        Observer.Expect('l11', 'E.BD r=XRM2/B/ x=XRM2/B/ lp=XRM2/B/ rp=XRM2/B/');
        Observer.Expect('l12', 'E.D r=XRM2/B/ x=XRM2/B/ lp=XRM2/B/ rp=XRM2/B/');
        Observer.Expect('l13', 'E.AD r=XRM2/B/ x=XRM2/B/ lp=XRM2/B/ rp=XRM2/B/');
        Observer.Expect('l14', 'S.AD r=XRM2/B/ rt=Yes rp=XRM2/B/');
        Observer.Expect('stored', '');
        Observer.Verify();
    end;

    var
        Log: Codeunit "LT XRM Cust Log";
}
