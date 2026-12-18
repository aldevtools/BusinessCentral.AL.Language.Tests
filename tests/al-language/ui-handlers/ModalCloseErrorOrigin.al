// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 59850-59857 and test codeunit 59860 (names LT EO ...)
// Probe: al-runner issue 6924. A ModalPageHandler (or an action it invokes) raises an error and the page's ListPart refuses the close in
//   OnQueryClosePage. Corpus PR 2350 measured the handler error when RunModal sits in a local procedure and FormCloseNotAllowed when the
//   test method calls RunModal itself under asserterror. Three things change together between those two: (1) the method that calls RunModal,
//   (2) where the page variable lives (and so when it goes out of scope), (3) whether asserterror wraps RunModal itself or a procedure call.
//   This grid separates them: page variable local to the test, local to a procedure, passed by var, a global of the test codeunit, a global
//   or local of another codeunit; asserterror in the test or inside the procedure that calls RunModal; Codeunit.Run, a [TryFunction] and
//   the RunModal result read (assignment, if, exit) in place of asserterror. Each cell has the handler error (Herr) and the action error
//   (Aerr), the close allowed (page and part return true) and refused (both return false), and reads the error text, error code and the
//   trace of the close triggers (Part / Page with the CloseAction each got, AfterAssert marks that the code after an inner asserterror ran).
// Area: error of RunModal (or of the call that holds it) when the modal page raised an error and its close is refused.
// Result: measured on 27.5, 28.5 and 29.0, identical on all three. Close allowed: the handler error (Dialog) or the action error
//   (TestWrapped:Dialog), trace Part:None|Page:OK. Close refused: the part refuses with None and the page is not asked (trace Part:None);
//   the error is FormCloseNotAllowed ("The page cannot be closed at this time.") when the asserterror statement itself holds the RunModal
//   call: `asserterror P.RunModal();`, `asserterror Act := P.RunModal();`, `asserterror if P.RunModal() = ... then`, in the test method or
//   inside a local or other-codeunit procedure, inside a Codeunit.Run target's OnRun, or inside a [TryFunction]. Whenever RunModal is
//   called one frame below the asserterror statement (a local or other-codeunit procedure, a var parameter, two procedures deep, exit()
//   of the result, Codeunit.Run, a [TryFunction]), a refused close leaves the handler or action error unchanged; the trace is the same.
//   Where the page variable lives (test method, procedure, var parameter, global of the test codeunit or of another codeunit) changes
//   nothing: the global-variable cells and the local-variable cells give the same results. A Commit before RunModal changes nothing.
//   So the element that decides is the asserterror statement being the caller of RunModal, not the method, not the page variable.
// Not measured: asserterror around an expression that holds RunModal one level inside a nested expression of another call; a page
//   whose OnQueryClosePage raises its own error; a test without asserterror (the test fails with the handler error in standalone runs,
//   a failing test cannot be a corpus case).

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
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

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
    procedure Direct_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Direct_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Direct_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Direct_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure DirectCommit_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure DirectCommit_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure DirectCommit_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure DirectCommit_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure ViaProc_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror LocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure ViaProc_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror LocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure ViaProc_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror LocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure ViaProc_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror LocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure A_VarParam_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror VarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure A_VarParam_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror VarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure A_VarParam_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror VarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure A_VarParam_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror VarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure A_VarParamTwoDeep_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Outer(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure A_VarParamTwoDeep_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Outer(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure A_VarParamTwoDeep_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Outer(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure A_VarParamTwoDeep_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Outer(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure B_GlobalViaProc_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror GlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure B_GlobalViaProc_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror GlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure B_GlobalViaProc_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror GlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure B_GlobalViaProc_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror GlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure E_GlobalDirect_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure E_GlobalDirect_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure E_GlobalDirect_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure E_GlobalDirect_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure C_AssertInProcLocalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        AssertLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure C_AssertInProcLocalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        AssertLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure C_AssertInProcLocalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        AssertLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure C_AssertInProcLocalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        AssertLocalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure C_AssertInProcVarP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        AssertVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure C_AssertInProcVarP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        AssertVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure C_AssertInProcVarP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        AssertVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure C_AssertInProcVarP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        AssertVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure C_AssertInProcGlobalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        AssertGlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure C_AssertInProcGlobalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        AssertGlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure C_AssertInProcGlobalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        AssertGlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure C_AssertInProcGlobalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        AssertGlobalP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuAssertLocalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuAssertLocalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuAssertLocalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuAssertLocalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuAssertVarP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuAssertVarP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuAssertVarP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuAssertVarP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuAssertGlobalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuAssertGlobalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuAssertGlobalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuAssertGlobalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Runner.AssertGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuLocalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuLocalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuLocalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuLocalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunLocal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuVarP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuVarP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuVarP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuVarP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunVar(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuGlobalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure D_OtherCuGlobalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuGlobalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure D_OtherCuGlobalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Runner.RunGlobal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_CuRunLocalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_CuRunLocalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_CuRunLocalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_CuRunLocalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_CuRunGlobalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_CuRunGlobalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_CuRunGlobalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_CuRunGlobalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_CuRunAssertInside_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_CuRunAssertInside_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_CuRunAssertInside_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_CuRunAssertInside_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_TryLocalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_TryLocalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_TryLocalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_TryLocalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_TryVarP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_TryVarP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_TryVarP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_TryVarP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_TryGlobalP_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure F_TryGlobalP_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_TryGlobalP_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure F_TryGlobalP_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ResultAssign_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ResultAssign_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ResultAssign_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ResultAssign_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ResultIf_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ResultIf_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ResultIf_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ResultIf_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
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
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ExitProc_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ExitProc_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ExitProc_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ExitProc_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitP();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ExitVarProc_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ExitVarProc_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ExitVarProc_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ExitVarProc_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        P: Page "LT EO Wksht";
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        asserterror Act := ExitVarP(P);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ResultAssignGlobal_Herr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror Act := G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure G_ResultAssignGlobal_Herr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror Act := G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ResultAssignGlobal_Aerr_Allowed()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror Act := G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure G_ResultAssignGlobal_Aerr_Refused()
    var
        Row: Record "LT EO Row";
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT EO Runner";
        Act: Action;
        Ok: Boolean;
        
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Clear(G);
        asserterror Act := G.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('act', Format(Act));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Part:None');
        Observer.Expect('ok', 'No');
        Observer.Expect('act', 'None');
        Observer.Verify();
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
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HAct(var Modal: TestPage "LT EO Wksht")
    begin
        Modal.RaiseErr.Invoke();
    end;

    var
        T: Codeunit "LT EO Trace";
        G: Page "LT EO Wksht";
}
