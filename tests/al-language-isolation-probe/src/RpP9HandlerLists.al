namespace ALLanguage.IsolationProbe;

// Probe P9L (al-runner issue 9864, runner pull request 9869): test handler lists with several handlers of one kind, measured as a matrix
// over everything a test body can do around them. "LT RP P9L Lists" (79760) holds the cells, "LT RP Reader P9L" (79770) reads, for each
// cell, what the probe runners 61330 (TestIsolation = Codeunit) and 61331 (TestIsolation = Function) recorded: the trigger sequence,
// the reading the test body logged, and what OnAfterTestRun saw: GetLastErrorText, GetLastErrorCode and two facts of
// GetLastErrorCallStack (empty, and whether it names the test function; the frames themselves are the runner's). Same method and
// same runners as RpP9TwoHandlers.al. Ids 79760..79799, run as a group of their own (the reader has the highest test codeunit id).
//
// Handlers: MsgH1 adds 1, MsgH2 10, MsgH3 100 to Hits and each logs 'H<n>:<text>;' in Seen; MsgBoom adds 1000 and raises
// 'handler boom'; CfmYes answers true, CfmNo false, each logs 'Y:<q>;' or 'N:<q>;'; MsgR1..MsgR3 are MsgH1..MsgH3 declared in the
// reverse order. Lists: L2 'MsgH1,MsgH2' (L2r reversed), L3 'MsgH1,MsgH2,MsgH3', C2 'CfmYes,CfmNo', MC 'MsgH1,CfmYes', MCM
// 'MsgH2,CfmYes,MsgH1'. Every cell name starts with its row of the matrix:
//   A  what OnAfterTestRun reads: an unused handler alone; after a caught Confirm or StrMenu with no handler (asserterror); the test's own error
//   B  FilterPageBuilder.RunModal with no FilterPage handler: the return value, and the failure text with and without a Message
//   C  the state the next test reads: a codeunit global, a row written before a Commit, a row written after it; after an unused-handler
//      failure, after the test's own error, after a passing test, and after an own error with no handler list at all
//   D  where the Message or Confirm is raised: the test method, a local helper, a wrapper around it, another codeunit, an event
//      subscriber, a TryFunction; the own error raised in the test or in a helper
//   E  OnBeforeTestRun answers false (E_Skip, the runner skips the test) or true (E_Run); E_Next_Reads is the test that follows
//   F  counts and orders: no Message, two, four; both kinds in every combination; three Confirms; every order of three Message
//      handlers and of the mixed list; declaration order reversed (MsgR)
//   G  how the test ends, on L2, L2r and L3: Error(''), Error with a format, an error from a helper, a runtime error (division by
//      zero), an error before the first Message, after two Messages, asserterror then a clean end, asserterror then the own error,
//      and an error inside the first, second or only handler
//   H  TransactionModel AutoRollback, AutoCommit and None; RequiredTestIsolation = Function and Disabled (79763, 79764)
// Measured identically on a local BC 27.5, 28.5 and 29.0 (Linux, W1, en-US session) through the probe runners; only the C readings
// differ between the two runners (the row committed before the failure is gone under Function isolation), and the reader picks the
// reading of its runner. Under any other runner every reader test fails with "not run under a probe runner".
// What the readings say, in short (the exact values are the Expect lines of the reader):
//   * The first listed handler of a kind takes every dialog of that kind; the others are "not executed" in the order of the list.
//   * The failure text separates the names with ',' and puts a ',' after every unused name that has a later name in the list, even
//     when that later handler was used ('MsgH1,' for 'MsgH1,CfmYes' when only the Confirm was raised).
//   * A clean end with an unused handler fails the test with that text, code UnexecutedUIHandler, and the stack facts empty=No hasTest=No.
//   * The test's own error wins over the unused-handler check, at every raise site and every kind of end; the hook then reads the
//     own error. An error inside a handler reads 'handler boom' with code TestWrapped:Dialog; a handler that was never called fails the test.
//   * A caught (asserterror) error does not change the hook's reading: the unused-handler failure still wins.
//   * After the unused-handler failure the next test sees the same state as after the test's own error: the codeunit global stays,
//     the uncommitted row is gone, the committed one stays under Codeunit isolation and is gone under Function isolation.
//   * FilterPageBuilder.RunModal with no handler returns false without an error; an unused handler still fails the test afterwards.
//   * When OnBeforeTestRun answers false, the test body does not run and OnAfterTestRun is not called (the sequence is 'B' only).

codeunit 79760 "LT RP P9L Lists"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT RP Log";
        Helper: Codeunit "LT RP P9L Helper";
        Hits: Integer;
        Seen: Text;
        Extra: Text;
        Fn: Text;
        Flag: Text;
        Marker: Text;
        Choice: Integer;

    local procedure Start(FunctionName: Text)
    begin
        Hits := 0;
        Seen := '';
        Extra := '';
        Fn := FunctionName;
        Flag := FunctionName;
    end;

    local procedure Peek(FunctionName: Text)
    begin
        Fn := FunctionName;
    end;

    local procedure Rd(): Text
    begin
        exit('hits=' + Format(Hits) + ' seen=' + Seen + Extra);
    end;

    local procedure Seen2(): Text
    var
        BeforeRow: Record "LT RP Row";
        AfterRow: Record "LT RP Row";
    begin
        exit('flag=' + Flag + ' marker=' + Marker + ' hits=' + Format(Hits) + ' before=' + Format(BeforeRow.Get(RowKey('B'))) +
          ' after=' + Format(AfterRow.Get(RowKey('A'))));
    end;

    local procedure Note(Reading: Text)
    begin
        Log.Add(Codeunit::"LT RP P9L Lists", Fn, 'X read', Reading);
    end;

    local procedure RowKey(Part: Text): Code[50]
    begin
        exit(CopyStr('P9L-' + Log.RunnerTag() + '-' + Part, 1, 50));
    end;

    local procedure Mutate()
    var
        Row: Record "LT RP Row";
    begin
        if Row.Get(RowKey('B')) then
            Row.Delete();
        if Row.Get(RowKey('A')) then
            Row.Delete();
        Row.Init();
        Row."Key" := RowKey('B');
        Row.Insert();
        Commit();
        Row."Key" := RowKey('A');
        Row.Insert();
    end;

    local procedure Ask(Number: Integer)
    begin
        Extra += ' r' + Format(Number) + '=' + Format(Confirm('q' + Format(Number)));
    end;

    local procedure AskHelper()
    begin
        Ask(1);
    end;

    local procedure MsgHelper()
    begin
        Message('m1');
    end;

    local procedure MsgWrapper()
    begin
        MsgHelper();
    end;

    [TryFunction]
    local procedure TryMsg()
    begin
        Message('m1');
    end;

    local procedure ErrHelper()
    begin
        Error('boom');
    end;

    local procedure RuntimeFail()
    var
        Zero: Integer;
        Result: Integer;
    begin
        Result := 1 div Zero;
    end;

    local procedure RunFilterPage(): Boolean
    var
        FilterPage: FilterPageBuilder;
    begin
        FilterPage.AddTable('rows', Database::"LT RP Row");
        exit(FilterPage.RunModal());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure A_Plain_L2()
    begin
        Start('A_Plain_L2');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure A_Plain_L3()
    begin
        Start('A_Plain_L3');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,CfmYes')]
    procedure A_Plain_MC()
    begin
        Start('A_Plain_MC');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure A_CaughtConfirm_L2()
    begin
        Start('A_CaughtConfirm_L2');
        Message('m1');
        asserterror Ask(1);
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure A_CaughtConfirm_L3()
    begin
        Start('A_CaughtConfirm_L3');
        Message('m1');
        asserterror Ask(1);
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,CfmYes')]
    procedure A_CaughtStrMenu_MC()
    begin
        Start('A_CaughtStrMenu_MC');
        Message('m1');
        asserterror Choice := StrMenu('a,b');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure A_OwnError_L2()
    begin
        Start('A_OwnError_L2');
        Message('m1');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure A_OwnError_L3()
    begin
        Start('A_OwnError_L3');
        Message('m1');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,CfmYes')]
    procedure A_OwnError_MC()
    begin
        Start('A_OwnError_MC');
        Message('m1');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,CfmYes')]
    procedure B_FilterPage_MC_NoOther()
    begin
        Start('B_FilterPage_MC_NoOther');
        Extra := 'r=' + Format(RunFilterPage());
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure B_FilterPage_L3_NoMsg()
    begin
        Start('B_FilterPage_L3_NoMsg');
        Extra := 'r=' + Format(RunFilterPage());
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure B_FilterPage_L3_OneMsg()
    begin
        Start('B_FilterPage_L3_OneMsg');
        Message('m1');
        Extra := 'r=' + Format(RunFilterPage());
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure C1_L3_StateThenFail()
    begin
        Start('C1_L3_StateThenFail');
        Message('m1');
        Marker := 'changed';
        Mutate();
        Note(Rd());
    end;

    [Test]
    procedure C2_Read_After_L3()
    begin
        Peek('C2_Read_After_L3');
        Note(Seen2());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure C3_L2_StateThenOwnError()
    begin
        Start('C3_L2_StateThenOwnError');
        Message('m1');
        Marker := 'changed';
        Mutate();
        Note(Rd());
        Error('boom');
    end;

    [Test]
    procedure C4_Read_After_L2()
    begin
        Peek('C4_Read_After_L2');
        Note(Seen2());
    end;

    [Test]
    [HandlerFunctions('MsgH1')]
    procedure C5_L1_StateThenPass()
    begin
        Start('C5_L1_StateThenPass');
        Message('m1');
        Marker := 'changed';
        Mutate();
        Note(Rd());
    end;

    [Test]
    procedure C6_Read_After_Pass()
    begin
        Peek('C6_Read_After_Pass');
        Note(Seen2());
    end;

    [Test]
    procedure C7_NoList_StateThenOwnError()
    begin
        Start('C7_NoList_StateThenOwnError');
        Marker := 'changed';
        Mutate();
        Error('boom');
    end;

    [Test]
    procedure C8_Read_After_NoList()
    begin
        Peek('C8_Read_After_NoList');
        Note(Seen2());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure D_Msg_Test_L2()
    begin
        Start('D_Msg_Test_L2');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure D_Msg_Test_L3()
    begin
        Start('D_Msg_Test_L3');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure D_Msg_Helper_L2()
    begin
        Start('D_Msg_Helper_L2');
        MsgHelper();
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure D_Msg_Helper_L3()
    begin
        Start('D_Msg_Helper_L3');
        MsgHelper();
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure D_Msg_Wrapper_L2()
    begin
        Start('D_Msg_Wrapper_L2');
        MsgWrapper();
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure D_Msg_Wrapper_L3()
    begin
        Start('D_Msg_Wrapper_L3');
        MsgWrapper();
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure D_Msg_OtherCodeunit_L2()
    begin
        Start('D_Msg_OtherCodeunit_L2');
        Helper.Msg();
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure D_Msg_OtherCodeunit_L3()
    begin
        Start('D_Msg_OtherCodeunit_L3');
        Helper.Msg();
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure D_Msg_Subscriber_L2()
    begin
        Start('D_Msg_Subscriber_L2');
        Helper.RaiseMsg();
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure D_Msg_Subscriber_L3()
    begin
        Start('D_Msg_Subscriber_L3');
        Helper.RaiseMsg();
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure D_Msg_TryFunction_L2()
    begin
        Start('D_Msg_TryFunction_L2');
        if not TryMsg() then Extra += 'tryfailed';
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure D_Msg_TryFunction_L3()
    begin
        Start('D_Msg_TryFunction_L3');
        if not TryMsg() then Extra += 'tryfailed';
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('CfmYes,CfmNo')]
    procedure D_Confirm_Helper_C2()
    begin
        Start('D_Confirm_Helper_C2');
        AskHelper();
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure D_Err_Test_L2()
    begin
        Start('D_Err_Test_L2');
        Message('m1');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure D_Err_Test_L3()
    begin
        Start('D_Err_Test_L3');
        Message('m1');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure D_Err_Helper_L2()
    begin
        Start('D_Err_Helper_L2');
        Message('m1');
        Note(Rd());
        ErrHelper();
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure D_Err_Helper_L3()
    begin
        Start('D_Err_Helper_L3');
        Message('m1');
        Note(Rd());
        ErrHelper();
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure E_Skip_L2()
    begin
        Start('E_Skip_L2');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure E_Skip_L3()
    begin
        Start('E_Skip_L3');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure E_Run_L2()
    begin
        Start('E_Run_L2');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure E_Run_L3()
    begin
        Start('E_Run_L3');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    procedure E_Next_Reads()
    begin
        Peek('E_Next_Reads');
        Note(Seen2());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure F_L3_NoMsg()
    begin
        Start('F_L3_NoMsg');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure F_L3_TwoMsg()
    begin
        Start('F_L3_TwoMsg');
        Message('m1');
        Message('m2');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH2,CfmYes,MsgH1')]
    procedure F_MCM_None()
    begin
        Start('F_MCM_None');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH2,CfmYes,MsgH1')]
    procedure F_MCM_TwoEach()
    begin
        Start('F_MCM_TwoEach');
        Message('m1');
        Message('m2');
        Ask(1);
        Ask(2);
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,CfmYes')]
    procedure F_MC_OneMsg()
    begin
        Start('F_MC_OneMsg');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,CfmYes')]
    procedure F_MC_OneConfirm()
    begin
        Start('F_MC_OneConfirm');
        Ask(1);
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,CfmYes')]
    procedure F_MC_Both()
    begin
        Start('F_MC_Both');
        Message('m1');
        Ask(1);
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('CfmYes,CfmNo')]
    procedure F_C2_ThreeConfirms()
    begin
        Start('F_C2_ThreeConfirms');
        Ask(1);
        Ask(2);
        Ask(3);
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure F_L2_FourMsg()
    begin
        Start('F_L2_FourMsg');
        Message('m1');
        Message('m2');
        Message('m3');
        Message('m4');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH3,MsgH1,MsgH2')]
    procedure F_L3_Order_312()
    begin
        Start('F_L3_Order_312');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH3,MsgH1')]
    procedure F_L3_Order_231()
    begin
        Start('F_L3_Order_231');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH3,MsgH2,MsgH1')]
    procedure F_L3_Order_321()
    begin
        Start('F_L3_Order_321');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('CfmYes,MsgH2,MsgH1')]
    procedure F_MCM_Order_C21()
    begin
        Start('F_MCM_Order_C21');
        Message('m1');
        Ask(1);
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,CfmYes')]
    procedure F_MCM_Order_12C()
    begin
        Start('F_MCM_Order_12C');
        Message('m1');
        Ask(1);
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,CfmYes,MsgH2')]
    procedure F_MCM_Order_1C2()
    begin
        Start('F_MCM_Order_1C2');
        Message('m1');
        Ask(1);
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgR1,MsgR2,MsgR3')]
    procedure F_L3R_Order_123()
    begin
        Start('F_L3R_Order_123');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgR3,MsgR2,MsgR1')]
    procedure F_L3R_Order_321()
    begin
        Start('F_L3R_Order_321');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure G_ErrorEmpty_L2()
    begin
        Start('G_ErrorEmpty_L2');
        Message('m1');
        Note(Rd());
        Error('');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure G_ErrorFormat_L2()
    begin
        Start('G_ErrorFormat_L2');
        Message('m1');
        Note(Rd());
        Error('%1 failed', 'x');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure G_ErrorHelper_L2()
    begin
        Start('G_ErrorHelper_L2');
        Message('m1');
        Note(Rd());
        ErrHelper();
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure G_Runtime_L2()
    begin
        Start('G_Runtime_L2');
        Message('m1');
        Note(Rd());
        RuntimeFail();
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure G_BeforeFirstMsg_L2()
    begin
        Start('G_BeforeFirstMsg_L2');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure G_AfterTwoMsg_L2()
    begin
        Start('G_AfterTwoMsg_L2');
        Message('m1');
        Message('m2');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure G_AssertThenClean_L2()
    begin
        Start('G_AssertThenClean_L2');
        Message('m1');
        asserterror Error('inner');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure G_AssertThenOwn_L2()
    begin
        Start('G_AssertThenOwn_L2');
        Message('m1');
        asserterror Error('inner');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure G_ErrorEmpty_L2r()
    begin
        Start('G_ErrorEmpty_L2r');
        Message('m1');
        Note(Rd());
        Error('');
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure G_ErrorFormat_L2r()
    begin
        Start('G_ErrorFormat_L2r');
        Message('m1');
        Note(Rd());
        Error('%1 failed', 'x');
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure G_ErrorHelper_L2r()
    begin
        Start('G_ErrorHelper_L2r');
        Message('m1');
        Note(Rd());
        ErrHelper();
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure G_Runtime_L2r()
    begin
        Start('G_Runtime_L2r');
        Message('m1');
        Note(Rd());
        RuntimeFail();
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure G_BeforeFirstMsg_L2r()
    begin
        Start('G_BeforeFirstMsg_L2r');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure G_AfterTwoMsg_L2r()
    begin
        Start('G_AfterTwoMsg_L2r');
        Message('m1');
        Message('m2');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure G_AssertThenClean_L2r()
    begin
        Start('G_AssertThenClean_L2r');
        Message('m1');
        asserterror Error('inner');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgH1')]
    procedure G_AssertThenOwn_L2r()
    begin
        Start('G_AssertThenOwn_L2r');
        Message('m1');
        asserterror Error('inner');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure G_ErrorEmpty_L3()
    begin
        Start('G_ErrorEmpty_L3');
        Message('m1');
        Note(Rd());
        Error('');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure G_ErrorFormat_L3()
    begin
        Start('G_ErrorFormat_L3');
        Message('m1');
        Note(Rd());
        Error('%1 failed', 'x');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure G_ErrorHelper_L3()
    begin
        Start('G_ErrorHelper_L3');
        Message('m1');
        Note(Rd());
        ErrHelper();
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure G_Runtime_L3()
    begin
        Start('G_Runtime_L3');
        Message('m1');
        Note(Rd());
        RuntimeFail();
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure G_BeforeFirstMsg_L3()
    begin
        Start('G_BeforeFirstMsg_L3');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure G_AfterTwoMsg_L3()
    begin
        Start('G_AfterTwoMsg_L3');
        Message('m1');
        Message('m2');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure G_AssertThenClean_L3()
    begin
        Start('G_AssertThenClean_L3');
        Message('m1');
        asserterror Error('inner');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2,MsgH3')]
    procedure G_AssertThenOwn_L3()
    begin
        Start('G_AssertThenOwn_L3');
        Message('m1');
        asserterror Error('inner');
        Note(Rd());
        Error('boom');
    end;

    [Test]
    [HandlerFunctions('MsgBoom,MsgH2')]
    procedure G_HandlerError_L2()
    begin
        Start('G_HandlerError_L2');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgH2,MsgBoom')]
    procedure G_HandlerError_L2r()
    begin
        Start('G_HandlerError_L2r');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [HandlerFunctions('MsgBoom,MsgH2,MsgH3')]
    procedure G_HandlerError_L3()
    begin
        Start('G_HandlerError_L3');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure H_AutoRollback_L2()
    begin
        Start('H_AutoRollback_L2');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure H_AutoCommit_L2()
    begin
        Start('H_AutoCommit_L2');
        Message('m1');
        Note(Rd());
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure H_NoneModel_L2()
    begin
        Start('H_NoneModel_L2');
        Message('m1');
        Note(Rd());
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

    [MessageHandler]
    procedure MsgH3(Msg: Text[1024])
    begin
        Hits += 100;
        Seen += 'H3:' + Msg + ';';
    end;

    [MessageHandler]
    procedure MsgBoom(Msg: Text[1024])
    begin
        Hits += 1000;
        Seen += 'HB:' + Msg + ';';
        Note(Rd());
        Error('handler boom');
    end;

    [ConfirmHandler]
    procedure CfmYes(Question: Text[1024]; var Reply: Boolean)
    begin
        Seen += 'Y:' + Question + ';';
        Reply := true;
    end;

    [ConfirmHandler]
    procedure CfmNo(Question: Text[1024]; var Reply: Boolean)
    begin
        Seen += 'N:' + Question + ';';
        Reply := false;
    end;

    // Declared in the reverse order: the last declared is the first of the list 'MsgR1,MsgR2,MsgR3'.
    [MessageHandler]
    procedure MsgR3(Msg: Text[1024])
    begin
        Hits += 100;
        Seen += 'R3:' + Msg + ';';
    end;

    [MessageHandler]
    procedure MsgR2(Msg: Text[1024])
    begin
        Hits += 10;
        Seen += 'R2:' + Msg + ';';
    end;

    [MessageHandler]
    procedure MsgR1(Msg: Text[1024])
    begin
        Hits += 1;
        Seen += 'R1:' + Msg + ';';
    end;

}

codeunit 79761 "LT RP P9L Helper"
{
    procedure Msg()
    begin
        Message('m1');
    end;

    procedure RaiseMsg()
    begin
        OnRaiseMsg();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaiseMsg()
    begin
    end;
}

codeunit 79762 "LT RP P9L Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT RP P9L Helper", 'OnRaiseMsg', '', false, false)]
    local procedure OnRaiseMsg()
    begin
        Message('m1');
    end;
}

codeunit 79763 "LT RP P9L Req Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Log: Codeunit "LT RP Log";
        Hits: Integer;
        Seen: Text;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure H_ReqFunction_L2()
    begin
        Message('m1');
        Log.Add(Codeunit::"LT RP P9L Req Function", 'H_ReqFunction_L2', 'X read', 'hits=' + Format(Hits) + ' seen=' + Seen);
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
}

codeunit 79764 "LT RP P9L Req Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Log: Codeunit "LT RP Log";
        Hits: Integer;
        Seen: Text;

    [Test]
    [HandlerFunctions('MsgH1,MsgH2')]
    procedure H_ReqDisabled_L2()
    begin
        Message('m1');
        Log.Add(Codeunit::"LT RP P9L Req Disabled", 'H_ReqDisabled_L2', 'X read', 'hits=' + Format(Hits) + ' seen=' + Seen);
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
}

// The reader: the highest id of 79760..79799, so the runner runs it last.
codeunit 79770 "LT RP Reader P9L"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Cell(CodeunitId: Integer; FunctionName: Text): Text
    var
        Err: Text;
    begin
        Err := Log.DataOf(Runner(), CodeunitId, FunctionName, 'A No', 1);
        if Err = '<no entry>' then
            Err := Log.DataOf(Runner(), CodeunitId, FunctionName, 'A Yes', 1);
        exit('seq=[' + Log.Seq(Runner(), CodeunitId, FunctionName) + '] read=[' + Log.DataOf(Runner(), CodeunitId, FunctionName, 'X read', 1) +
          '] err=[' + Err + '] code=[' + Log.DataOf(Runner(), CodeunitId, FunctionName, 'A code', 1) + '] stack=[' +
          Log.DataOf(Runner(), CodeunitId, FunctionName, 'A stack', 1) + ']');
    end;

    [Test]
    procedure Read_A_Plain_L2()
    begin
        Expect('A_Plain_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'A_Plain_L2'));
    end;

    [Test]
    procedure Read_A_Plain_L3()
    begin
        Expect('A_Plain_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'A_Plain_L3'));
    end;

    [Test]
    procedure Read_A_Plain_MC()
    begin
        Expect('A_Plain_MC', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: CfmYes] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'A_Plain_MC'));
    end;

    [Test]
    procedure Read_A_CaughtConfirm_L2()
    begin
        Expect('A_CaughtConfirm_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'A_CaughtConfirm_L2'));
    end;

    [Test]
    procedure Read_A_CaughtConfirm_L3()
    begin
        Expect('A_CaughtConfirm_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'A_CaughtConfirm_L3'));
    end;

    [Test]
    procedure Read_A_CaughtStrMenu_MC()
    begin
        Expect('A_CaughtStrMenu_MC', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: CfmYes] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'A_CaughtStrMenu_MC'));
    end;

    [Test]
    procedure Read_A_OwnError_L2()
    begin
        Expect('A_OwnError_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'A_OwnError_L2'));
    end;

    [Test]
    procedure Read_A_OwnError_L3()
    begin
        Expect('A_OwnError_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'A_OwnError_L3'));
    end;

    [Test]
    procedure Read_A_OwnError_MC()
    begin
        Expect('A_OwnError_MC', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'A_OwnError_MC'));
    end;

    [Test]
    procedure Read_B_FilterPage_MC_NoOther()
    begin
        Expect('B_FilterPage_MC_NoOther', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=r=No] err=[The following UI handlers were not executed: MsgH1,CfmYes] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'B_FilterPage_MC_NoOther'));
    end;

    [Test]
    procedure Read_B_FilterPage_L3_NoMsg()
    begin
        Expect('B_FilterPage_L3_NoMsg', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=r=No] err=[The following UI handlers were not executed: MsgH1,MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'B_FilterPage_L3_NoMsg'));
    end;

    [Test]
    procedure Read_B_FilterPage_L3_OneMsg()
    begin
        Expect('B_FilterPage_L3_OneMsg', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;r=No] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'B_FilterPage_L3_OneMsg'));
    end;

    [Test]
    procedure Read_C1_L3_StateThenFail()
    begin
        Expect('C1_L3_StateThenFail', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'C1_L3_StateThenFail'));
    end;

    [Test]
    procedure Read_C2_Read_After_L3()
    begin
        Expect('C2_Read_After_L3', Pick('seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=C1_L3_StateThenFail marker=changed hits=1 before=Yes after=No] err=[] code=[] stack=[empty=Yes hasTest=No]', 'seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=C1_L3_StateThenFail marker=changed hits=1 before=No after=No] err=[] code=[] stack=[empty=Yes hasTest=No]'), Cell(Codeunit::"LT RP P9L Lists", 'C2_Read_After_L3'));
    end;

    [Test]
    procedure Read_C3_L2_StateThenOwnError()
    begin
        Expect('C3_L2_StateThenOwnError', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'C3_L2_StateThenOwnError'));
    end;

    [Test]
    procedure Read_C4_Read_After_L2()
    begin
        Expect('C4_Read_After_L2', Pick('seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=C3_L2_StateThenOwnError marker=changed hits=1 before=Yes after=No] err=[] code=[] stack=[empty=Yes hasTest=No]', 'seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=C3_L2_StateThenOwnError marker=changed hits=1 before=No after=No] err=[] code=[] stack=[empty=Yes hasTest=No]'), Cell(Codeunit::"LT RP P9L Lists", 'C4_Read_After_L2'));
    end;

    [Test]
    procedure Read_C5_L1_StateThenPass()
    begin
        Expect('C5_L1_StateThenPass', 'seq=[B ; X read ; A Yes ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[] code=[] stack=[empty=Yes hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'C5_L1_StateThenPass'));
    end;

    [Test]
    procedure Read_C6_Read_After_Pass()
    begin
        Expect('C6_Read_After_Pass', Pick('seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=C5_L1_StateThenPass marker=changed hits=1 before=Yes after=Yes] err=[] code=[] stack=[empty=Yes hasTest=No]', 'seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=C5_L1_StateThenPass marker=changed hits=1 before=No after=No] err=[] code=[] stack=[empty=Yes hasTest=No]'), Cell(Codeunit::"LT RP P9L Lists", 'C6_Read_After_Pass'));
    end;

    [Test]
    procedure Read_C7_NoList_StateThenOwnError()
    begin
        Expect('C7_NoList_StateThenOwnError', 'seq=[B ; A No ; A code ; A stack] read=[<no entry>] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'C7_NoList_StateThenOwnError'));
    end;

    [Test]
    procedure Read_C8_Read_After_NoList()
    begin
        Expect('C8_Read_After_NoList', Pick('seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=C7_NoList_StateThenOwnError marker=changed hits=0 before=Yes after=No] err=[] code=[] stack=[empty=Yes hasTest=No]', 'seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=C7_NoList_StateThenOwnError marker=changed hits=0 before=No after=No] err=[] code=[] stack=[empty=Yes hasTest=No]'), Cell(Codeunit::"LT RP P9L Lists", 'C8_Read_After_NoList'));
    end;

    [Test]
    procedure Read_D_Msg_Test_L2()
    begin
        Expect('D_Msg_Test_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_Test_L2'));
    end;

    [Test]
    procedure Read_D_Msg_Test_L3()
    begin
        Expect('D_Msg_Test_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_Test_L3'));
    end;

    [Test]
    procedure Read_D_Msg_Helper_L2()
    begin
        Expect('D_Msg_Helper_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_Helper_L2'));
    end;

    [Test]
    procedure Read_D_Msg_Helper_L3()
    begin
        Expect('D_Msg_Helper_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_Helper_L3'));
    end;

    [Test]
    procedure Read_D_Msg_Wrapper_L2()
    begin
        Expect('D_Msg_Wrapper_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_Wrapper_L2'));
    end;

    [Test]
    procedure Read_D_Msg_Wrapper_L3()
    begin
        Expect('D_Msg_Wrapper_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_Wrapper_L3'));
    end;

    [Test]
    procedure Read_D_Msg_OtherCodeunit_L2()
    begin
        Expect('D_Msg_OtherCodeunit_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_OtherCodeunit_L2'));
    end;

    [Test]
    procedure Read_D_Msg_OtherCodeunit_L3()
    begin
        Expect('D_Msg_OtherCodeunit_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_OtherCodeunit_L3'));
    end;

    [Test]
    procedure Read_D_Msg_Subscriber_L2()
    begin
        Expect('D_Msg_Subscriber_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_Subscriber_L2'));
    end;

    [Test]
    procedure Read_D_Msg_Subscriber_L3()
    begin
        Expect('D_Msg_Subscriber_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_Subscriber_L3'));
    end;

    [Test]
    procedure Read_D_Msg_TryFunction_L2()
    begin
        Expect('D_Msg_TryFunction_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_TryFunction_L2'));
    end;

    [Test]
    procedure Read_D_Msg_TryFunction_L3()
    begin
        Expect('D_Msg_TryFunction_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Msg_TryFunction_L3'));
    end;

    [Test]
    procedure Read_D_Confirm_Helper_C2()
    begin
        Expect('D_Confirm_Helper_C2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=Y:q1; r1=Yes] err=[The following UI handlers were not executed: CfmNo] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'D_Confirm_Helper_C2'));
    end;

    [Test]
    procedure Read_D_Err_Test_L2()
    begin
        Expect('D_Err_Test_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'D_Err_Test_L2'));
    end;

    [Test]
    procedure Read_D_Err_Test_L3()
    begin
        Expect('D_Err_Test_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'D_Err_Test_L3'));
    end;

    [Test]
    procedure Read_D_Err_Helper_L2()
    begin
        Expect('D_Err_Helper_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'D_Err_Helper_L2'));
    end;

    [Test]
    procedure Read_D_Err_Helper_L3()
    begin
        Expect('D_Err_Helper_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'D_Err_Helper_L3'));
    end;

    [Test]
    procedure Read_E_Skip_L2()
    begin
        Expect('E_Skip_L2', 'seq=[B] read=[<no entry>] err=[<no entry>] code=[<no entry>] stack=[<no entry>]', Cell(Codeunit::"LT RP P9L Lists", 'E_Skip_L2'));
    end;

    [Test]
    procedure Read_E_Skip_L3()
    begin
        Expect('E_Skip_L3', 'seq=[B] read=[<no entry>] err=[<no entry>] code=[<no entry>] stack=[<no entry>]', Cell(Codeunit::"LT RP P9L Lists", 'E_Skip_L3'));
    end;

    [Test]
    procedure Read_E_Run_L2()
    begin
        Expect('E_Run_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'E_Run_L2'));
    end;

    [Test]
    procedure Read_E_Run_L3()
    begin
        Expect('E_Run_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'E_Run_L3'));
    end;

    [Test]
    procedure Read_E_Next_Reads()
    begin
        Expect('E_Next_Reads', Pick('seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=E_Run_L3 marker=changed hits=1 before=Yes after=No] err=[] code=[] stack=[empty=Yes hasTest=No]', 'seq=[B ; X read ; A Yes ; A code ; A stack] read=[flag=E_Run_L3 marker=changed hits=1 before=No after=No] err=[] code=[] stack=[empty=Yes hasTest=No]'), Cell(Codeunit::"LT RP P9L Lists", 'E_Next_Reads'));
    end;

    [Test]
    procedure Read_F_L3_NoMsg()
    begin
        Expect('F_L3_NoMsg', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=] err=[The following UI handlers were not executed: MsgH1,MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_L3_NoMsg'));
    end;

    [Test]
    procedure Read_F_L3_TwoMsg()
    begin
        Expect('F_L3_TwoMsg', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=2 seen=H1:m1;H1:m2;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_L3_TwoMsg'));
    end;

    [Test]
    procedure Read_F_MCM_None()
    begin
        Expect('F_MCM_None', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=] err=[The following UI handlers were not executed: MsgH2,CfmYes,MsgH1] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_MCM_None'));
    end;

    [Test]
    procedure Read_F_MCM_TwoEach()
    begin
        Expect('F_MCM_TwoEach', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=20 seen=H2:m1;H2:m2;Y:q1;Y:q2; r1=Yes r2=Yes] err=[The following UI handlers were not executed: MsgH1] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_MCM_TwoEach'));
    end;

    [Test]
    procedure Read_F_MC_OneMsg()
    begin
        Expect('F_MC_OneMsg', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: CfmYes] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_MC_OneMsg'));
    end;

    [Test]
    procedure Read_F_MC_OneConfirm()
    begin
        Expect('F_MC_OneConfirm', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=Y:q1; r1=Yes] err=[The following UI handlers were not executed: MsgH1,] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_MC_OneConfirm'));
    end;

    [Test]
    procedure Read_F_MC_Both()
    begin
        Expect('F_MC_Both', 'seq=[B ; X read ; A Yes ; A code ; A stack] read=[hits=1 seen=H1:m1;Y:q1; r1=Yes] err=[] code=[] stack=[empty=Yes hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_MC_Both'));
    end;

    [Test]
    procedure Read_F_C2_ThreeConfirms()
    begin
        Expect('F_C2_ThreeConfirms', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=Y:q1;Y:q2;Y:q3; r1=Yes r2=Yes r3=Yes] err=[The following UI handlers were not executed: CfmNo] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_C2_ThreeConfirms'));
    end;

    [Test]
    procedure Read_F_L2_FourMsg()
    begin
        Expect('F_L2_FourMsg', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=4 seen=H1:m1;H1:m2;H1:m3;H1:m4;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_L2_FourMsg'));
    end;

    [Test]
    procedure Read_F_L3_Order_312()
    begin
        Expect('F_L3_Order_312', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=100 seen=H3:m1;] err=[The following UI handlers were not executed: MsgH1,MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_L3_Order_312'));
    end;

    [Test]
    procedure Read_F_L3_Order_231()
    begin
        Expect('F_L3_Order_231', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=10 seen=H2:m1;] err=[The following UI handlers were not executed: MsgH3,MsgH1] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_L3_Order_231'));
    end;

    [Test]
    procedure Read_F_L3_Order_321()
    begin
        Expect('F_L3_Order_321', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=100 seen=H3:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH1] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_L3_Order_321'));
    end;

    [Test]
    procedure Read_F_MCM_Order_C21()
    begin
        Expect('F_MCM_Order_C21', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=10 seen=H2:m1;Y:q1; r1=Yes] err=[The following UI handlers were not executed: MsgH1] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_MCM_Order_C21'));
    end;

    [Test]
    procedure Read_F_MCM_Order_12C()
    begin
        Expect('F_MCM_Order_12C', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;Y:q1; r1=Yes] err=[The following UI handlers were not executed: MsgH2,] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_MCM_Order_12C'));
    end;

    [Test]
    procedure Read_F_MCM_Order_1C2()
    begin
        Expect('F_MCM_Order_1C2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;Y:q1; r1=Yes] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_MCM_Order_1C2'));
    end;

    [Test]
    procedure Read_F_L3R_Order_123()
    begin
        Expect('F_L3R_Order_123', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=R1:m1;] err=[The following UI handlers were not executed: MsgR2,MsgR3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_L3R_Order_123'));
    end;

    [Test]
    procedure Read_F_L3R_Order_321()
    begin
        Expect('F_L3R_Order_321', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=100 seen=R3:m1;] err=[The following UI handlers were not executed: MsgR2,MsgR1] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'F_L3R_Order_321'));
    end;

    [Test]
    procedure Read_G_ErrorEmpty_L2()
    begin
        Expect('G_ErrorEmpty_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_ErrorEmpty_L2'));
    end;

    [Test]
    procedure Read_G_ErrorFormat_L2()
    begin
        Expect('G_ErrorFormat_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[x failed] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_ErrorFormat_L2'));
    end;

    [Test]
    procedure Read_G_ErrorHelper_L2()
    begin
        Expect('G_ErrorHelper_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_ErrorHelper_L2'));
    end;

    [Test]
    procedure Read_G_Runtime_L2()
    begin
        Expect('G_Runtime_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[Attempted to divide by zero.] code=[AL:DivideByZero] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_Runtime_L2'));
    end;

    [Test]
    procedure Read_G_BeforeFirstMsg_L2()
    begin
        Expect('G_BeforeFirstMsg_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_BeforeFirstMsg_L2'));
    end;

    [Test]
    procedure Read_G_AfterTwoMsg_L2()
    begin
        Expect('G_AfterTwoMsg_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=2 seen=H1:m1;H1:m2;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_AfterTwoMsg_L2'));
    end;

    [Test]
    procedure Read_G_AssertThenClean_L2()
    begin
        Expect('G_AssertThenClean_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'G_AssertThenClean_L2'));
    end;

    [Test]
    procedure Read_G_AssertThenOwn_L2()
    begin
        Expect('G_AssertThenOwn_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_AssertThenOwn_L2'));
    end;

    [Test]
    procedure Read_G_ErrorEmpty_L2r()
    begin
        Expect('G_ErrorEmpty_L2r', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=10 seen=H2:m1;] err=[] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_ErrorEmpty_L2r'));
    end;

    [Test]
    procedure Read_G_ErrorFormat_L2r()
    begin
        Expect('G_ErrorFormat_L2r', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=10 seen=H2:m1;] err=[x failed] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_ErrorFormat_L2r'));
    end;

    [Test]
    procedure Read_G_ErrorHelper_L2r()
    begin
        Expect('G_ErrorHelper_L2r', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=10 seen=H2:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_ErrorHelper_L2r'));
    end;

    [Test]
    procedure Read_G_Runtime_L2r()
    begin
        Expect('G_Runtime_L2r', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=10 seen=H2:m1;] err=[Attempted to divide by zero.] code=[AL:DivideByZero] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_Runtime_L2r'));
    end;

    [Test]
    procedure Read_G_BeforeFirstMsg_L2r()
    begin
        Expect('G_BeforeFirstMsg_L2r', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_BeforeFirstMsg_L2r'));
    end;

    [Test]
    procedure Read_G_AfterTwoMsg_L2r()
    begin
        Expect('G_AfterTwoMsg_L2r', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=20 seen=H2:m1;H2:m2;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_AfterTwoMsg_L2r'));
    end;

    [Test]
    procedure Read_G_AssertThenClean_L2r()
    begin
        Expect('G_AssertThenClean_L2r', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=10 seen=H2:m1;] err=[The following UI handlers were not executed: MsgH1] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'G_AssertThenClean_L2r'));
    end;

    [Test]
    procedure Read_G_AssertThenOwn_L2r()
    begin
        Expect('G_AssertThenOwn_L2r', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=10 seen=H2:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_AssertThenOwn_L2r'));
    end;

    [Test]
    procedure Read_G_ErrorEmpty_L3()
    begin
        Expect('G_ErrorEmpty_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_ErrorEmpty_L3'));
    end;

    [Test]
    procedure Read_G_ErrorFormat_L3()
    begin
        Expect('G_ErrorFormat_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[x failed] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_ErrorFormat_L3'));
    end;

    [Test]
    procedure Read_G_ErrorHelper_L3()
    begin
        Expect('G_ErrorHelper_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_ErrorHelper_L3'));
    end;

    [Test]
    procedure Read_G_Runtime_L3()
    begin
        Expect('G_Runtime_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[Attempted to divide by zero.] code=[AL:DivideByZero] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_Runtime_L3'));
    end;

    [Test]
    procedure Read_G_BeforeFirstMsg_L3()
    begin
        Expect('G_BeforeFirstMsg_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=0 seen=] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_BeforeFirstMsg_L3'));
    end;

    [Test]
    procedure Read_G_AfterTwoMsg_L3()
    begin
        Expect('G_AfterTwoMsg_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=2 seen=H1:m1;H1:m2;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_AfterTwoMsg_L3'));
    end;

    [Test]
    procedure Read_G_AssertThenClean_L3()
    begin
        Expect('G_AssertThenClean_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2,MsgH3] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'G_AssertThenClean_L3'));
    end;

    [Test]
    procedure Read_G_AssertThenOwn_L3()
    begin
        Expect('G_AssertThenOwn_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[boom] code=[Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_AssertThenOwn_L3'));
    end;

    [Test]
    procedure Read_G_HandlerError_L2()
    begin
        Expect('G_HandlerError_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1000 seen=HB:m1;] err=[handler boom] code=[TestWrapped:Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_HandlerError_L2'));
    end;

    [Test]
    procedure Read_G_HandlerError_L2r()
    begin
        Expect('G_HandlerError_L2r', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=10 seen=H2:m1;] err=[The following UI handlers were not executed: MsgBoom] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'G_HandlerError_L2r'));
    end;

    [Test]
    procedure Read_G_HandlerError_L3()
    begin
        Expect('G_HandlerError_L3', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1000 seen=HB:m1;] err=[handler boom] code=[TestWrapped:Dialog] stack=[empty=No hasTest=Yes]', Cell(Codeunit::"LT RP P9L Lists", 'G_HandlerError_L3'));
    end;

    [Test]
    procedure Read_H_AutoRollback_L2()
    begin
        Expect('H_AutoRollback_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'H_AutoRollback_L2'));
    end;

    [Test]
    procedure Read_H_AutoCommit_L2()
    begin
        Expect('H_AutoCommit_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'H_AutoCommit_L2'));
    end;

    [Test]
    procedure Read_H_NoneModel_L2()
    begin
        Expect('H_NoneModel_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Lists", 'H_NoneModel_L2'));
    end;

    [Test]
    procedure Read_H_ReqFunction_L2()
    begin
        Expect('H_ReqFunction_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Req Function", 'H_ReqFunction_L2'));
    end;

    [Test]
    procedure Read_H_ReqDisabled_L2()
    begin
        Expect('H_ReqDisabled_L2', 'seq=[B ; X read ; A No ; A code ; A stack] read=[hits=1 seen=H1:m1;] err=[The following UI handlers were not executed: MsgH2] code=[UnexecutedUIHandler] stack=[empty=No hasTest=No]', Cell(Codeunit::"LT RP P9L Req Disabled", 'H_ReqDisabled_L2'));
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

    // The reading under runner 61330 (TestIsolation = Codeunit) or under runner 61331 (TestIsolation = Function).
    local procedure Pick(UnderCodeunit: Text; UnderFunction: Text): Text
    begin
        if Runner() = 61330 then
            exit(UnderCodeunit);
        exit(UnderFunction);
    end;

    local procedure Expect(Probe: Text; Expected: Text; Observed: Text)
    begin
        if Observed <> Expected then
            Error('%1: expected [%2], observed [%3]', Probe, Expected, Observed);
    end;

    var
        Log: Codeunit "LT RP Log";
}
