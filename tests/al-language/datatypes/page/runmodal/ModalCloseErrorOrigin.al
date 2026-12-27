// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 59850-59857 and test codeunit 59860 (names LT EO ...)
// local object: a worksheet page with a refusing part, an action that raises, and a trace of the close triggers are the subject, called from different frames; no shared fixture has them.
// Probe: al-runner issue 6924. A ModalPageHandler (or an action it invokes) raises an error and the page's ListPart refuses the close in
//   OnQueryClosePage. The error of RunModal is FormCloseNotAllowed when the test method calls RunModal itself under asserterror, and the
//   handler error when RunModal sits in a local procedure. Three things change together between those two: (1) the method that calls
//   RunModal, (2) where the page variable lives (and so when it goes out of scope), (3) whether asserterror wraps RunModal itself or a
//   procedure call. This grid separates them: page variable local to the test, local to a procedure, passed by var, a global of the test
//   codeunit, a global or local of another codeunit; asserterror in the test or inside the procedure that calls RunModal; Codeunit.Run,
//   a [TryFunction] and the RunModal result read (assignment, if, exit) in place of asserterror. The Page_RunModal_TryFunction_* cells put the
//   asserterror inside a [TryFunction]: in its body around RunModal, in its body around a call of a procedure that holds RunModal, and in a
//   procedure the try body calls. Each cell has the handler error (HandlerError) or, for a sample of the locations, the action error
//   (ActionError), the close allowed (page and part return true) and refused (both return false), and reads the error text, error code and
//   the trace of the close triggers. Trace marks: H = the handler ran, A = the page action ran, Part / Page with the CloseAction each got,
//   AfterAssert = the code after an inner asserterror ran. In a refused close the handler or action error is never the one the caller sees
//   when FormCloseNotAllowed is raised, so H and A in the trace show that the handler (and the action) ran and raised before the close.
// Area: error of RunModal (or of the call that holds it) when the modal page raised an error and its close is refused.
// Result: measured on 27.5, 28.5 and 29.0, identical on all three. Close allowed: the handler error (Dialog) or the action error
//   (TestWrapped:Dialog), trace H|Part:None|Page:OK (H|A|... for the action error). Close refused: the part refuses with None and the page is
//   not asked (trace H|Part:None); the error is FormCloseNotAllowed ("The page cannot be closed at this time.") when the asserterror
//   statement itself holds the RunModal call: `asserterror P.RunModal();`, `asserterror Act := P.RunModal();`, `asserterror if P.RunModal() = ... then`,
//   in the test method, inside a local or other-codeunit procedure, inside a Codeunit.Run target's OnRun, or inside a [TryFunction] (the try
//   returns true and GetLastErrorCode inside it is FormCloseNotAllowed; also when the asserterror is in a procedure that the try body calls).
//   Whenever RunModal is called one frame below the asserterror statement (a local or other-codeunit procedure, a var parameter, two procedures
//   deep, exit() of the result, Codeunit.Run; a [TryFunction] whose body holds the RunModal, called without an asserterror in the try:
//   it returns false), a refused close leaves the handler or action error unchanged (GetLastErrorText); the trace is the same. Where the page variable lives (test method, procedure, var parameter, global of the test
//   codeunit or of another codeunit) changes nothing: the global-variable cells and the local-variable cells give the same results.
//   A Commit before RunModal changes nothing (cells in ModalFormsWrites.al). So the element that decides is the asserterror statement
//   being the caller of RunModal, not the method, not the page variable, not whether a [TryFunction] is around it.
// Not measured: asserterror around an expression that holds RunModal one level inside a nested expression of another call; a page
//   whose OnQueryClosePage raises its own error; a test without asserterror (the test fails with the handler error in standalone runs,
//   a failing test cannot be a corpus case); the action error in the locations that have only HandlerError cells (the result is the same in
//   the sampled locations).

table 59850 "LT EO Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 59851 "LT EO Trace"
{
    SingleInstance = true;

    procedure Reset(PageOk: Boolean; PartOk: Boolean)
    begin
        Trace := '';
        AllowPage := PageOk;
        AllowPart := PartOk;
    end;

    procedure Add(Source: Text; CloseAction: Action)
    begin
        Mark(Source + ':' + Format(CloseAction, 0, 9));
    end;

    procedure Mark(Text: Text)
    begin
        if Trace <> '' then
            Trace += '|';
        Trace += Text;
    end;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;

    procedure IsCloseAllowed(Source: Text): Boolean
    begin
        if Source = 'Page' then
            exit(AllowPage);
        exit(AllowPart);
    end;

    var
        Trace: Text;
        AllowPage: Boolean;
        AllowPart: Boolean;
}

page 59852 "LT EO Part"
{
    PageType = ListPart;
    SourceTable = "LT EO Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT EO Trace";
    begin
        T.Add('Part', CloseAction);
        exit(T.IsCloseAllowed('Part'));
    end;
}

page 59853 "LT EO Wksht"
{
    PageType = Worksheet;
    SourceTable = "LT EO Row";
    layout { area(Content) { part(Lines0; "LT EO Part") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() var T: Codeunit "LT EO Trace"; begin T.Mark('A'); Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT EO Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

codeunit 59854 "LT EO Runner"
{
    var
        G: Page "LT EO Wksht";

    procedure RunLocal()
    var
        P: Page "LT EO Wksht";
    begin
        P.RunModal();
    end;

    procedure RunVar(var P: Page "LT EO Wksht")
    begin
        P.RunModal();
    end;

    procedure RunGlobal()
    begin
        Clear(G);
        G.RunModal();
    end;

    procedure AssertLocal()
    var
        P: Page "LT EO Wksht";
        T: Codeunit "LT EO Trace";
    begin
        asserterror P.RunModal();
        T.Mark('AfterAssert');
    end;

    procedure AssertVar(var P: Page "LT EO Wksht")
    var
        T: Codeunit "LT EO Trace";
    begin
        asserterror P.RunModal();
        T.Mark('AfterAssert');
    end;

    procedure AssertGlobal()
    var
        T: Codeunit "LT EO Trace";
    begin
        Clear(G);
        asserterror G.RunModal();
        T.Mark('AfterAssert');
    end;
}

codeunit 59855 "LT EO Run Cu Local"
{
    trigger OnRun()
    var
        P: Page "LT EO Wksht";
    begin
        P.RunModal();
    end;
}

codeunit 59856 "LT EO Run Cu Global"
{
    trigger OnRun()
    begin
        G.RunModal();
    end;

    var
        G: Page "LT EO Wksht";
}

codeunit 59857 "LT EO Run Cu Assert"
{
    trigger OnRun()
    var
        P: Page "LT EO Wksht";
        T: Codeunit "LT EO Trace";
    begin
        asserterror P.RunModal();
        T.Mark('AfterAssert');
    end;
}

codeunit 59860 "LT EO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_Direct_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_Direct_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_Direct_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_Direct_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ViaProc_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror LocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ViaProc_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror LocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_ViaProc_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror LocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_ViaProc_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror LocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_VarParam_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror VarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_VarParam_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror VarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_VarParamTwoDeep_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Outer(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_VarParamTwoDeep_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Outer(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_GlobalViaProc_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror GlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_GlobalViaProc_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror GlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_GlobalDirect_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_GlobalDirect_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssertInProcLocalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        AssertLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssertInProcLocalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        AssertLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_AssertInProcLocalP_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        AssertLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_AssertInProcLocalP_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        AssertLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssertInProcVarP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        AssertVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssertInProcVarP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        AssertVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssertInProcGlobalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        AssertGlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssertInProcGlobalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        AssertGlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuAssertLocalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuAssertLocalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_OtherCuAssertLocalP_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_OtherCuAssertLocalP_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuAssertVarP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuAssertVarP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuAssertGlobalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuAssertGlobalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuLocalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuLocalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_OtherCuLocalP_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_OtherCuLocalP_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuVarP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuVarP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuGlobalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_OtherCuGlobalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CuRunLocalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Local");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CuRunLocalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Local");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_CuRunLocalP_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Local");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_CuRunLocalP_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Local");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CuRunGlobalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Global");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CuRunGlobalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Global");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CuRunAssertInside_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Assert");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CuRunAssertInside_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Assert");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Expect('ok', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_CuRunAssertInside_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Assert");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_CuRunAssertInside_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := Codeunit.Run(Codeunit::"LT EO Run Cu Assert");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Expect('ok', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryLocalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := TryLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryLocalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := TryLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_TryLocalP_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := TryLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_TryLocalP_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := TryLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryVarP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := TryVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryVarP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Ok := TryVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryGlobalP_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Clear(G);
        Ok := TryGlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryGlobalP_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        Clear(G);
        Ok := TryGlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ResultAssign_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ResultAssign_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_ResultAssign_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_ResultAssign_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ResultIf_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror if P.RunModal() = Action::OK then
            Ok := true;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ResultIf_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror if P.RunModal() = Action::OK then
            Ok := true;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('ok', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ExitProc_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ExitProc_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ExitVarProc_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ExitVarProc_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ResultAssignGlobal_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror Act := G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ResultAssignGlobal_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror Act := G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryFunction_AssertRunModalInTry_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryAssertDirect();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'Handler failure');
        Observer.Expect('error code inside the try', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryFunction_AssertRunModalInTry_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryAssertDirect();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'The page cannot be closed at this time.');
        Observer.Expect('error code inside the try', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_TryFunction_AssertRunModalInTry_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryAssertDirect();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'Page failure');
        Observer.Expect('error code inside the try', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_TryFunction_AssertRunModalInTry_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryAssertDirect();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'The page cannot be closed at this time.');
        Observer.Expect('error code inside the try', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryFunction_AssertCallInTry_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryAssertCallLocalP();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'Handler failure');
        Observer.Expect('error code inside the try', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryFunction_AssertCallInTry_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryAssertCallLocalP();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'Handler failure');
        Observer.Expect('error code inside the try', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_TryFunction_AssertCallInTry_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryAssertCallLocalP();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'Page failure');
        Observer.Expect('error code inside the try', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_TryFunction_AssertCallInTry_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryAssertCallLocalP();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'Page failure');
        Observer.Expect('error code inside the try', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryFunction_AssertInProcCalledByTry_HandlerError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryCallsAssertLocalP();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'Handler failure');
        Observer.Expect('error code inside the try', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_TryFunction_AssertInProcCalledByTry_HandlerError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryCallsAssertLocalP();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'The page cannot be closed at this time.');
        Observer.Expect('error code inside the try', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_TryFunction_AssertInProcCalledByTry_ActionError_CloseAllowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryCallsAssertLocalP();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'Page failure');
        Observer.Expect('error code inside the try', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_TryFunction_AssertInProcCalledByTry_ActionError_CloseRefused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        TryText := '';
        TryCode := '';
        Ok := TryCallsAssertLocalP();
        Observer.Observe('try result', Format(Ok));
        Observer.Observe('error text inside the try', TryText);
        Observer.Observe('error code inside the try', TryCode);
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('try result', 'Yes');
        Observer.Expect('error text inside the try', 'The page cannot be closed at this time.');
        Observer.Expect('error code inside the try', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryAssertDirect()
    var
        P: Page "LT EO Wksht";
    begin
        asserterror P.RunModal();
        TryText := GetLastErrorText();
        TryCode := GetLastErrorCode();
        ClearLastError();
        T.Mark('AfterAssert');
    end;

    [TryFunction]
    local procedure TryAssertCallLocalP()
    begin
        asserterror LocalP();
        TryText := GetLastErrorText();
        TryCode := GetLastErrorCode();
        ClearLastError();
        T.Mark('AfterAssert');
    end;

    [TryFunction]
    local procedure TryCallsAssertLocalP()
    begin
        AssertLocalP();
        TryText := GetLastErrorText();
        TryCode := GetLastErrorCode();
        ClearLastError();
    end;

    local procedure LocalP()
    var
        P: Page "LT EO Wksht";
    begin
        P.RunModal();
    end;

    local procedure VarP(var P: Page "LT EO Wksht")
    begin
        P.RunModal();
    end;

    local procedure Outer(var P: Page "LT EO Wksht")
    begin
        Inner(P);
    end;

    local procedure Inner(var P: Page "LT EO Wksht")
    begin
        P.RunModal();
    end;

    local procedure GlobalP()
    begin
        G.RunModal();
    end;

    local procedure AssertLocalP()
    var
        P: Page "LT EO Wksht";
    begin
        asserterror P.RunModal();
        T.Mark('AfterAssert');
    end;

    local procedure AssertVarP(var P: Page "LT EO Wksht")
    begin
        asserterror P.RunModal();
        T.Mark('AfterAssert');
    end;

    local procedure AssertGlobalP()
    begin
        asserterror G.RunModal();
        T.Mark('AfterAssert');
    end;

    [TryFunction]
    local procedure TryLocalP()
    var
        P: Page "LT EO Wksht";
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryVarP(var P: Page "LT EO Wksht")
    begin
        P.RunModal();
    end;

    [TryFunction]
    local procedure TryGlobalP()
    begin
        G.RunModal();
    end;

    local procedure ExitP(): Action
    var
        P: Page "LT EO Wksht";
    begin
        exit(P.RunModal());
    end;

    local procedure ExitVarP(var P: Page "LT EO Wksht"): Action
    begin
        exit(P.RunModal());
    end;

    [ModalPageHandler]
    procedure HErr(var Modal: TestPage "LT EO Wksht")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HAct(var Modal: TestPage "LT EO Wksht")
    begin
        T.Mark('H');
        Modal.RaiseErr.Invoke();
    end;

    var
        T: Codeunit "LT EO Trace";
        G: Page "LT EO Wksht";
        TryText: Text;
        TryCode: Text;
}
