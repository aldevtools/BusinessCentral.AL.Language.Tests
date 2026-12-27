// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-restart-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT Y56 Seq Probe (93602, LTY56SeqProbe.Codeunit.al)
// Probe (al-runner PR 11089): under "Test Runner - Isol. Codeunit" (130450) a test codeunit's OnRun makes a sequence and takes one
//   number, and its tests restart it more than once. LTY56SeqProbe.Codeunit.al pins one Restart (Y56-O-R: the later codeunit reads
//   Current 1, Next 2, as OnRun left it). What does a later test codeunit see after two, three and ten Restarts in a row, and after
//   one Restart in each of two tests?
// Every test has [HandlerFunctions] and uses the handler, so the Linux legs do not send the codeunit to the hub
// (see RqIsolationModes.al).

codeunit 93612 "LT Y56 RS1 Restarts Again"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT Y56 Seq Probe";

    // The test tool's discovery step runs OnRun once more before the run (Y35OnRunStorage.al): OnRun starts its sequences again.
    trigger OnRun()
    var
        Name: Text;
    begin
        foreach Name in SequenceNames() do begin
            Probe.Fresh(Name, 1);
            Probe.TakeNext(Name);
        end;
    end;

    [Test]
    [HandlerFunctions('Y56RsMsgHandler')]
    procedure RS1_Act()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Message('y56');
        NumberSequence.Restart('Y56-RS-1', 30, false);

        NumberSequence.Restart('Y56-RS-2', 30, false);
        NumberSequence.Restart('Y56-RS-2', 40, false);

        NumberSequence.Restart('Y56-RS-3', 30, false);
        NumberSequence.Restart('Y56-RS-3', 40, false);
        NumberSequence.Restart('Y56-RS-3', 50, false);

        for I := 1 to 10 do
            NumberSequence.Restart('Y56-RS-10', 100 + I, false);

        NumberSequence.Restart('Y56-RS-T', 30, false);

        Observer.Observe('same_1', Probe.State('Y56-RS-1'));
        Observer.Observe('same_2', Probe.State('Y56-RS-2'));
        Observer.Observe('same_3', Probe.State('Y56-RS-3'));
        Observer.Observe('same_10', Probe.State('Y56-RS-10'));
        Observer.Observe('same_t', Probe.State('Y56-RS-T'));
        Observer.Expect('same_1', 'false/30');
        Observer.Expect('same_2', 'false/40');
        Observer.Expect('same_3', 'false/50');
        Observer.Expect('same_10', 'false/110');
        Observer.Expect('same_t', 'false/30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Y56RsMsgHandler')]
    procedure RS2_ActInASecondTest()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('y56');
        NumberSequence.Restart('Y56-RS-T', 40, false);
        Observer.Observe('second_t', Probe.State('Y56-RS-T'));
        Observer.Expect('second_t', 'false/40');
        Observer.Verify();
    end;

    local procedure SequenceNames() Names: List of [Text]
    begin
        Names.Add('Y56-RS-1');
        Names.Add('Y56-RS-2');
        Names.Add('Y56-RS-3');
        Names.Add('Y56-RS-10');
        Names.Add('Y56-RS-T');
    end;

    [MessageHandler]
    procedure Y56RsMsgHandler(Msg: Text)
    begin
    end;
}

codeunit 93613 "LT Y56 RS2 Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LT Y56 Seq Probe";

    [Test]
    [HandlerFunctions('Y56RsReadMsgHandler')]
    procedure RS_LaterCodeunitSeesWhatOnRunLeft()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('y56');
        Observer.Observe('later_1', Probe.State('Y56-RS-1'));
        Observer.Observe('later_2', Probe.State('Y56-RS-2'));
        Observer.Observe('later_3', Probe.State('Y56-RS-3'));
        Observer.Observe('later_10', Probe.State('Y56-RS-10'));
        Observer.Observe('later_t', Probe.State('Y56-RS-T'));
        Observer.Observe('next_1', Probe.TakeNext('Y56-RS-1'));
        Observer.Observe('next_2', Probe.TakeNext('Y56-RS-2'));
        Observer.Observe('next_3', Probe.TakeNext('Y56-RS-3'));
        Observer.Observe('next_10', Probe.TakeNext('Y56-RS-10'));
        Observer.Observe('next_t', Probe.TakeNext('Y56-RS-T'));
        Observer.Expect('later_1', 'false/1');
        Observer.Expect('later_2', 'false/1');
        Observer.Expect('later_3', 'false/1');
        Observer.Expect('later_10', 'false/1');
        Observer.Expect('later_t', 'false/1');
        Observer.Expect('next_1', '2');
        Observer.Expect('next_2', '2');
        Observer.Expect('next_3', '2');
        Observer.Expect('next_10', '2');
        Observer.Expect('next_t', '2');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure Y56RsReadMsgHandler(Msg: Text)
    begin
    end;
}
