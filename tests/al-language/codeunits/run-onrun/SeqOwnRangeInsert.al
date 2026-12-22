// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects below (ids 96870-96888, prefix "NSQR")
// Probe (al-runner issue 10496): what a LATER test codeunit reads of a NumberSequence that a test codeunit's own OnRun made, after its
//   tests under codeunit isolation (runner 130450) took numbers with Range, deleted and inserted it again with another seed and increment,
//   or after its OnRun itself took numbers. Adds cells to SeqLaterCodeunitCodeunit.al and SeqRestartRollback.al (this folder).
// Shape: each cell's OnRun makes NSQR-<cell> (CompanyWide = true, seed 1, increment 1), P cells take numbers in OnRun, and commits.
//   A_Seed commits a row, B_Act does the steps (then, in some cells, a Record insert and an asserterror), C_Later reads Current and takes
//   a Next and asserts what the codeunit read. "NSQR Z Reader" reads Current (A_Current) and takes a Next (B_Next) of every sequence.
//   - G1-G6: Range of 1, 2 and 100 numbers, without and with an asserterror (with and without a write).
//   - I1-I3: Delete and Insert(500, 5): no rollback, Next then write and asserterror, asserterror with no write.
//   - P1-P5: OnRun takes numbers, then the test takes a Next, Restarts or Deletes (with write and asserterror, or with no rollback).
//   - N1: OnRun takes 2; Restart, a Record write, then a Next, then asserterror. Runs after "NSQR Z Reader", so
//     "NSQR N1 Reader" is its later codeunit.
// Measured on BC 28.5 as a standalone app; CI passed the cells up to N1 on 27, 28 and 29, and checks the reader of N1 on all three.
codeunit 96871 "NSQR Probe"
{
    procedure State(Name: Text): Text
    begin
        if NumberSequence.Exists(Name, true) then
            exit(Format(NumberSequence.Current(Name, true), 0, 9));
        exit('missing');
    end;

    procedure TakeNext(Name: Text): Text
    begin
        if NumberSequence.Exists(Name, true) then
            exit(Format(NumberSequence.Next(Name, true), 0, 9));
        exit('missing');
    end;

    procedure Fresh(Name: Text)
    begin
        if NumberSequence.Exists(Name, true) then
            NumberSequence.Delete(Name, true);
        NumberSequence.Insert(Name, 1, 1, true);
    end;

    procedure Seed()
    var
        Row: Record "NSQR Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert(false);
        Commit();
    end;

    procedure WriteRow()
    var
        Row: Record "NSQR Row";
    begin
        Row.Id := 2;
        Row.Insert(false);
    end;
}

table 96870 "NSQR Row"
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
}

// G1: range:1
codeunit 96872 "NSQR G1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-G1');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        Log('range:G1', Format(NumberSequence.Range('NSQR-G1', 1, true), 0, 9));
        Log('after:G1', Probe.State('NSQR-G1'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:G1', Probe.State('NSQR-G1') + '/' + Probe.TakeNext('NSQR-G1'));
        Observer.Expect('range:G1', '1');
        Observer.Expect('after:G1', '1');
        Observer.Expect('later:G1', '1/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// G2: range:2
codeunit 96873 "NSQR G2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-G2');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        Log('range:G2', Format(NumberSequence.Range('NSQR-G2', 2, true), 0, 9));
        Log('after:G2', Probe.State('NSQR-G2'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:G2', Probe.State('NSQR-G2') + '/' + Probe.TakeNext('NSQR-G2'));
        Observer.Expect('range:G2', '1');
        Observer.Expect('after:G2', '2');
        Observer.Expect('later:G2', '2/3');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// G3: range:100
codeunit 96874 "NSQR G3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-G3');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        Log('range:G3', Format(NumberSequence.Range('NSQR-G3', 100, true), 0, 9));
        Log('after:G3', Probe.State('NSQR-G3'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:G3', Probe.State('NSQR-G3') + '/' + Probe.TakeNext('NSQR-G3'));
        Observer.Expect('range:G3', '1');
        Observer.Expect('after:G3', '100');
        Observer.Expect('later:G3', '100/101');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// G4: range:2, write, asserterror
codeunit 96875 "NSQR G4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-G4');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        Log('range:G4', Format(NumberSequence.Range('NSQR-G4', 2, true), 0, 9));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after:G4', Probe.State('NSQR-G4'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:G4', Probe.State('NSQR-G4') + '/' + Probe.TakeNext('NSQR-G4'));
        Observer.Expect('range:G4', '1');
        Observer.Expect('after:G4', '2');
        Observer.Expect('later:G4', '2/3');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// G5: range:100, asserterror
codeunit 96876 "NSQR G5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-G5');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        Log('range:G5', Format(NumberSequence.Range('NSQR-G5', 100, true), 0, 9));
        asserterror Error('probe');
        Log('after:G5', Probe.State('NSQR-G5'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:G5', Probe.State('NSQR-G5') + '/' + Probe.TakeNext('NSQR-G5'));
        Observer.Expect('range:G5', '1');
        Observer.Expect('after:G5', '100');
        Observer.Expect('later:G5', '100/101');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// G6: range:1, write, asserterror
codeunit 96877 "NSQR G6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-G6');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        Log('range:G6', Format(NumberSequence.Range('NSQR-G6', 1, true), 0, 9));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after:G6', Probe.State('NSQR-G6'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:G6', Probe.State('NSQR-G6') + '/' + Probe.TakeNext('NSQR-G6'));
        Observer.Expect('range:G6', '1');
        Observer.Expect('after:G6', '1');
        Observer.Expect('later:G6', '1/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// I1: di
codeunit 96878 "NSQR I1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-I1');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        NumberSequence.Delete('NSQR-I1', true);
        NumberSequence.Insert('NSQR-I1', 500, 5, true);
        Log('after:I1', Probe.State('NSQR-I1'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:I1', Probe.State('NSQR-I1') + '/' + Probe.TakeNext('NSQR-I1'));
        Observer.Expect('after:I1', '500');
        Observer.Expect('later:I1', '500/500');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// I2: di, next, write, asserterror
codeunit 96879 "NSQR I2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-I2');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        NumberSequence.Delete('NSQR-I2', true);
        NumberSequence.Insert('NSQR-I2', 500, 5, true);
        Log('next:I2', Probe.TakeNext('NSQR-I2'));
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after:I2', Probe.State('NSQR-I2'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:I2', Probe.State('NSQR-I2') + '/' + Probe.TakeNext('NSQR-I2'));
        Observer.Expect('next:I2', '500');
        Observer.Expect('after:I2', '1');
        Observer.Expect('later:I2', '1/1');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// I3: di, asserterror
codeunit 96880 "NSQR I3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-I3');
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        NumberSequence.Delete('NSQR-I3', true);
        NumberSequence.Insert('NSQR-I3', 500, 5, true);
        asserterror Error('probe');
        Log('after:I3', Probe.State('NSQR-I3'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:I3', Probe.State('NSQR-I3') + '/' + Probe.TakeNext('NSQR-I3'));
        Observer.Expect('after:I3', '500');
        Observer.Expect('later:I3', '500/500');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// P1: OnRun takes 2; next
codeunit 96881 "NSQR P1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-P1');
        Log('onrun:P1', Probe.TakeNext('NSQR-P1'));
        Log('onrun:P1', Probe.TakeNext('NSQR-P1'));
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        Log('next:P1', Probe.TakeNext('NSQR-P1'));
        Log('after:P1', Probe.State('NSQR-P1'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:P1', Probe.State('NSQR-P1') + '/' + Probe.TakeNext('NSQR-P1'));
        Observer.Expect('onrun:P1', '1');
        Observer.Expect('onrun:P1', '2');
        Observer.Expect('next:P1', '3');
        Observer.Expect('after:P1', '3');
        Observer.Expect('later:P1', '3/4');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// P2: OnRun takes 1; restart, write, asserterror
codeunit 96882 "NSQR P2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-P2');
        Log('onrun:P2', Probe.TakeNext('NSQR-P2'));
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        NumberSequence.Restart('NSQR-P2', 1000, true);
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after:P2', Probe.State('NSQR-P2'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:P2', Probe.State('NSQR-P2') + '/' + Probe.TakeNext('NSQR-P2'));
        Observer.Expect('onrun:P2', '1');
        Observer.Expect('after:P2', '1');
        Observer.Expect('later:P2', '1/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// P3: OnRun takes 1; delete, write, asserterror
codeunit 96883 "NSQR P3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-P3');
        Log('onrun:P3', Probe.TakeNext('NSQR-P3'));
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        NumberSequence.Delete('NSQR-P3', true);
        Probe.WriteRow();
        asserterror Error('probe');
        Log('after:P3', Probe.State('NSQR-P3'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:P3', Probe.State('NSQR-P3') + '/' + Probe.TakeNext('NSQR-P3'));
        Observer.Expect('onrun:P3', '1');
        Observer.Expect('after:P3', '1');
        Observer.Expect('later:P3', '1/2');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// P4: OnRun takes 1; restart
codeunit 96884 "NSQR P4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-P4');
        Log('onrun:P4', Probe.TakeNext('NSQR-P4'));
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        NumberSequence.Restart('NSQR-P4', 1000, true);
        Log('after:P4', Probe.State('NSQR-P4'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:P4', Probe.State('NSQR-P4') + '/' + Probe.TakeNext('NSQR-P4'));
        Observer.Expect('onrun:P4', '1');
        Observer.Expect('after:P4', '1000');
        Observer.Expect('later:P4', '1000/1000');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// P5: OnRun takes 1; delete
codeunit 96885 "NSQR P5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-P5');
        Log('onrun:P5', Probe.TakeNext('NSQR-P5'));
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        NumberSequence.Delete('NSQR-P5', true);
        Log('after:P5', Probe.State('NSQR-P5'));
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:P5', Probe.State('NSQR-P5') + '/' + Probe.TakeNext('NSQR-P5'));
        Observer.Expect('onrun:P5', '1');
        Observer.Expect('after:P5', 'missing');
        Observer.Expect('later:P5', 'missing/missing');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

codeunit 96886 "NSQR Z Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Current()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqr');
        Observer.Observe('cur:G1', Probe.State('NSQR-G1'));
        Observer.Observe('cur:G2', Probe.State('NSQR-G2'));
        Observer.Observe('cur:G3', Probe.State('NSQR-G3'));
        Observer.Observe('cur:G4', Probe.State('NSQR-G4'));
        Observer.Observe('cur:G5', Probe.State('NSQR-G5'));
        Observer.Observe('cur:G6', Probe.State('NSQR-G6'));
        Observer.Observe('cur:I1', Probe.State('NSQR-I1'));
        Observer.Observe('cur:I2', Probe.State('NSQR-I2'));
        Observer.Observe('cur:I3', Probe.State('NSQR-I3'));
        Observer.Observe('cur:P1', Probe.State('NSQR-P1'));
        Observer.Observe('cur:P2', Probe.State('NSQR-P2'));
        Observer.Observe('cur:P3', Probe.State('NSQR-P3'));
        Observer.Observe('cur:P4', Probe.State('NSQR-P4'));
        Observer.Observe('cur:P5', Probe.State('NSQR-P5'));
        Observer.Expect('cur:G1', '1');
        Observer.Expect('cur:G2', '1');
        Observer.Expect('cur:G3', '1');
        Observer.Expect('cur:G4', '1');
        Observer.Expect('cur:G5', '1');
        Observer.Expect('cur:G6', '1');
        Observer.Expect('cur:I1', '1');
        Observer.Expect('cur:I2', '1');
        Observer.Expect('cur:I3', '1');
        Observer.Expect('cur:P1', '2');
        Observer.Expect('cur:P2', '1');
        Observer.Expect('cur:P3', '1');
        Observer.Expect('cur:P4', '1');
        Observer.Expect('cur:P5', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Next()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqr');
        Observer.Observe('next:G1', Probe.TakeNext('NSQR-G1'));
        Observer.Observe('next:G2', Probe.TakeNext('NSQR-G2'));
        Observer.Observe('next:G3', Probe.TakeNext('NSQR-G3'));
        Observer.Observe('next:G4', Probe.TakeNext('NSQR-G4'));
        Observer.Observe('next:G5', Probe.TakeNext('NSQR-G5'));
        Observer.Observe('next:G6', Probe.TakeNext('NSQR-G6'));
        Observer.Observe('next:I1', Probe.TakeNext('NSQR-I1'));
        Observer.Observe('next:I2', Probe.TakeNext('NSQR-I2'));
        Observer.Observe('next:I3', Probe.TakeNext('NSQR-I3'));
        Observer.Observe('next:P1', Probe.TakeNext('NSQR-P1'));
        Observer.Observe('next:P2', Probe.TakeNext('NSQR-P2'));
        Observer.Observe('next:P3', Probe.TakeNext('NSQR-P3'));
        Observer.Observe('next:P4', Probe.TakeNext('NSQR-P4'));
        Observer.Observe('next:P5', Probe.TakeNext('NSQR-P5'));
        Observer.Expect('next:G1', '1');
        Observer.Expect('next:G2', '1');
        Observer.Expect('next:G3', '1');
        Observer.Expect('next:G4', '1');
        Observer.Expect('next:G5', '1');
        Observer.Expect('next:G6', '1');
        Observer.Expect('next:I1', '1');
        Observer.Expect('next:I2', '1');
        Observer.Expect('next:I3', '1');
        Observer.Expect('next:P1', '3');
        Observer.Expect('next:P2', '2');
        Observer.Expect('next:P3', '2');
        Observer.Expect('next:P4', '2');
        Observer.Expect('next:P5', '2');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

// N1: OnRun takes 2; restart, write, next, asserterror
codeunit 96887 "NSQR N1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";
        Keys: List of [Text];
        Values: List of [Text];

    trigger OnRun()
    begin
        Probe.Fresh('NSQR-N1');
        Log('onrun:N1', Probe.TakeNext('NSQR-N1'));
        Log('onrun:N1', Probe.TakeNext('NSQR-N1'));
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_Seed()
    begin
        Message('nsqr');
        Probe.Seed();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure B_Act()
    begin
        Message('nsqr');
        NumberSequence.Restart('NSQR-N1', 1002, true);
        Probe.WriteRow();
        Log('next:N1', Probe.TakeNext('NSQR-N1'));
        asserterror Error('probe');
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure C_Later()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('nsqr');
        for I := 1 to Keys.Count() do
            Observer.Observe(Keys.Get(I), Values.Get(I));
        Observer.Observe('later:N1', Probe.State('NSQR-N1') + '/' + Probe.TakeNext('NSQR-N1'));
        Observer.Expect('onrun:N1', '1');
        Observer.Expect('onrun:N1', '2');
        Observer.Expect('next:N1', '1002');
        Observer.Expect('later:N1', '2/3');
        Observer.Verify();
    end;

    local procedure Log(K: Text; V: Text)
    begin
        Keys.Add(K);
        Values.Add(V);
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}

codeunit 96888 "NSQR N1 Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "NSQR Probe";

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure A_CurrentAndNext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('nsqr');
        Observer.Observe('cur:N1', Probe.State('NSQR-N1'));
        Observer.Observe('next:N1', Probe.TakeNext('NSQR-N1'));
        Observer.Expect('cur:N1', '2');
        Observer.Expect('next:N1', '3');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text)
    begin
    end;
}
