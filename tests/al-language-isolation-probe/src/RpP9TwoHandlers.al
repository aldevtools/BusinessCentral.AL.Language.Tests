namespace ALLanguage.IsolationProbe;

// Probe P9 (al-runner #9712): two handlers of one kind in one [HandlerFunctions] list. "LT RP P9 Two Handlers" (79420) holds the
// cells; "LT RP Reader P9" (79421) reads, for each cell, what the probe runners 61330 and 61331 recorded: the trigger sequence,
// the reading the test body logged, and the GetLastErrorText() that OnAfterTestRun saw.
//
// Why this app: a test that binds two handlers of one kind leaves one of them unused, and BC then fails the test with "The
// following UI handlers were not executed: <names>" whenever its body ends without an error. That failure is the measurement,
// and it cannot be asserted from AL inside the test (reports/reporthandler/AeReportHandler.al:6 of the main app); only a runner's
// OnAfterTestRun sees it, so these cells run under the probe runners of this app, which only the Windows nightly runs. The cells
// have their own id range (79420..79421, run as a group of its own, the reader last), because 61330..61349 has no free id below
// "LT RP Reader" (61346).
//
// Cells. MsgH1 adds 1 and MsgH2 adds 10 to a global and each logs 'H<n>:<text>;'; CfmYes replies true and CfmNo false. The
// declaration order is fixed; the [HandlerFunctions] list order changes. Each test body ends without an error and logs
// 'X read' with what it saw:
//   P9_OneMessage_H1First, P9_OneMessage_H2First: one Message, the list in both orders;
//   P9_TwoMessages_H1First, P9_TwoMessages_H2First: two Messages (does the first handler take both?);
//   P9_NeitherCalled: no Message (which handlers BC lists, in which order);
//   P9_Confirm_YesFirst, P9_Confirm_NoFirst: one Confirm, the list in both orders;
//   P9_OneHandler_Control: one handler, one Message (the test passes).
// The 4 "ends clean" cells of the draft (an unused second handler, both orders; neither called; a Confirm pair) are these same
// tests: in this model every cell ends clean, so the one-Message cells are the unused-handler cells.
codeunit 79420 "LT RP P9 Two Handlers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT RP Log";
        Hits: Integer;
        Seen: Text;

    local procedure Note(FunctionName: Text; Reading: Text)
    begin
        Log.Add(Codeunit::"LT RP P9 Two Handlers", FunctionName, 'X read', Reading);
    end;

    local procedure Messages(Count: Integer): Text
    begin
        Hits := 0;
        Seen := '';
        if Count >= 1 then
            Message('m1');
        if Count >= 2 then
            Message('m2');
        exit('hits=' + Format(Hits) + ' seen=' + Seen);
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure P9_OneMessage_H1First()
    begin
        Note('P9_OneMessage_H1First', Messages(1));
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure P9_OneMessage_H2First()
    begin
        Note('P9_OneMessage_H2First', Messages(1));
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure P9_TwoMessages_H1First()
    begin
        Note('P9_TwoMessages_H1First', Messages(2));
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure P9_TwoMessages_H2First()
    begin
        Note('P9_TwoMessages_H2First', Messages(2));
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure P9_NeitherCalled()
    begin
        Note('P9_NeitherCalled', Messages(0));
    end;

    [Test]
    [HandlerFunctions('CfmYes,CfmNo')]
    procedure P9_Confirm_YesFirst()
    begin
        Note('P9_Confirm_YesFirst', 'reply=' + Format(Confirm('q1')));
    end;

    [Test]
    [HandlerFunctions('CfmNo,CfmYes')]
    procedure P9_Confirm_NoFirst()
    begin
        Note('P9_Confirm_NoFirst', 'reply=' + Format(Confirm('q1')));
    end;

    [Test]
    [HandlerFunctions('MsgH1')]
    procedure P9_OneHandler_Control()
    begin
        Note('P9_OneHandler_Control', Messages(1));
    end;

    [MessageHandler]
    procedure MsgH1(Msg: Text[1024])
    begin
        Hits += 1;
        Seen += 'H1:' + Msg + ';';
    end;

    [MessageHandler]
    procedure MsgH2(Msg: Text[1024])
    begin
        Hits += 10;
        Seen += 'H2:' + Msg + ';';
    end;

    [ConfirmHandler]
    procedure CfmYes(Question: Text[1024]; var Reply: Boolean)
    begin
        Reply := true;
    end;

    [ConfirmHandler]
    procedure CfmNo(Question: Text[1024]; var Reply: Boolean)
    begin
        Reply := false;
    end;
}

// What the probe runners recorded for "LT RP P9 Two Handlers" (79420). The highest id of 79420..79421, so the runner runs it last.
// Each test states the reading expected and fails with "expected [...], observed [...]"; a red row is the measurement. Under any
// other runner every test fails with "not run under a probe runner".
// Expected values: the per-test results (pass, or the "not executed" text) and the logged readings of a local BC 29.0.54011.57673
// (Linux, W1, en-US session), run there under Microsoft's runner (al runtests), as the probe runners cannot be chosen there; the
// trigger sequence 'B ; X read ; A No' follows P2_Fails of "LT RP Reader" (61346).
codeunit 79421 "LT RP Reader P9"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Cell(FunctionName: Text): Text
    var
        Seq: Text;
        Err: Text;
    begin
        Seq := Log.Seq(Runner(), Codeunit::"LT RP P9 Two Handlers", FunctionName);
        Err := Log.DataOf(Runner(), Codeunit::"LT RP P9 Two Handlers", FunctionName, 'A No', 1);
        if Err = '<no entry>' then
            Err := Log.DataOf(Runner(), Codeunit::"LT RP P9 Two Handlers", FunctionName, 'A Yes', 1);
        exit('seq=[' + Seq + '] read=[' + Log.DataOf(Runner(), Codeunit::"LT RP P9 Two Handlers", FunctionName, 'X read', 1) +
          '] err=[' + Err + ']');
    end;

    [Test]
    procedure Read_P9_OneMessage_H1First()
    begin
        Expect('P9 OneMessage H1First', 'seq=[B ; X read ; A No] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2]', Cell('P9_OneMessage_H1First'));
    end;

    [Test]
    procedure Read_P9_OneMessage_H2First()
    begin
        Expect('P9 OneMessage H2First', 'seq=[B ; X read ; A No] read=[hits=10 seen=H2:m1;] err=[The following UI handlers were not executed: MsgH1]', Cell('P9_OneMessage_H2First'));
    end;

    [Test]
    procedure Read_P9_TwoMessages_H1First()
    begin
        Expect('P9 TwoMessages H1First', 'seq=[B ; X read ; A No] read=[hits=2 seen=H1:m1;H1:m2;] err=[The following UI handlers were not executed: MsgH2]', Cell('P9_TwoMessages_H1First'));
    end;

    [Test]
    procedure Read_P9_TwoMessages_H2First()
    begin
        Expect('P9 TwoMessages H2First', 'seq=[B ; X read ; A No] read=[hits=20 seen=H2:m1;H2:m2;] err=[The following UI handlers were not executed: MsgH1]', Cell('P9_TwoMessages_H2First'));
    end;

    [Test]
    procedure Read_P9_NeitherCalled()
    begin
        Expect('P9 NeitherCalled', 'seq=[B ; X read ; A No] read=[hits=0 seen=] err=[The following UI handlers were not executed: MsgH1,MsgH2]', Cell('P9_NeitherCalled'));
    end;

    [Test]
    procedure Read_P9_Confirm_YesFirst()
    begin
        Expect('P9 Confirm YesFirst', 'seq=[B ; X read ; A No] read=[reply=Yes] err=[The following UI handlers were not executed: CfmNo]', Cell('P9_Confirm_YesFirst'));
    end;

    [Test]
    procedure Read_P9_Confirm_NoFirst()
    begin
        Expect('P9 Confirm NoFirst', 'seq=[B ; X read ; A No] read=[reply=No] err=[The following UI handlers were not executed: CfmYes]', Cell('P9_Confirm_NoFirst'));
    end;

    [Test]
    procedure Read_P9_OneHandler_Control()
    begin
        Expect('P9 OneHandler Control', 'seq=[B ; X read ; A Yes] read=[hits=1 seen=H1:m1;] err=[]', Cell('P9_OneHandler_Control'));
    end;

    local procedure Runner(): Integer
    var
        RunnerId: Integer;
    begin
        RunnerId := Log.CurrentRunner();
        if not (RunnerId in [61330, 61331]) then
            Error('not run under a probe runner (61330 or 61331): the current runner id is %1', RunnerId);
        exit(RunnerId);
    end;

    local procedure Expect(Probe: Text; Expected: Text; Observed: Text)
    begin
        if Observed <> Expected then
            Error('%1: expected [%2], observed [%3]', Probe, Expected, Observed);
    end;

    var
        Log: Codeunit "LT RP Log";
}
