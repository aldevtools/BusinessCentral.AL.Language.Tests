// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 59902-59906 and test codeunit 59906 (names LT MF ...)
// local object: a worksheet page with a refusing part, an action that raises, and a trace of the close triggers are the subject; no shared fixture has them.
// Probe: al-runner issue 6924. ModalCloseErrorOrigin.al found that a refused modal close raises
//   FormCloseNotAllowed when the asserterror statement itself holds the RunModal call, else the handler's (or the action's) error stays. This
//   file measures the statement forms: begin..end with one and with several statements (RunModal first, middle, last, after an assignment),
//   if with = <> and reversed operands, a comparison with a variable, else branch, nested if, RunModal in the then or the else branch,
//   an assigned comparison, case (on the result and with RunModal in a branch), not, the result as the argument of a procedure (first and
//   second argument, after another call), in a Format call, while, repeat and for loops, the static form Page.RunModal(Id) (plain, in
//   begin..end, assigned, in an if, with a record, as an argument), the same forms one frame below the asserterror (a local procedure that
//   holds the RunModal), and the asserterror with those forms inside a local procedure. Each form with a handler error and a close refused,
//   an action error and a close refused, and a handler error and the close allowed. Trace: Part / Page with the CloseAction each got; Then,
//   Else, Loop, S1..S3 mark statements of the form; AfterAssert marks the code after an asserterror inside a procedure.
// Trace marks: H = the ModalPageHandler ran and raised, A = the page action ran and raised; they come first in every trace, so a refused
//   close that shows FormCloseNotAllowed also shows that the handler (and the action) ran before the close triggers.
// Area: error of RunModal after the modal page raised an error, by statement form.
// Result: measured on 27.5, 28.5 and 29.0 (identical). Close refused: the part answers false, the page is not asked (trace H|Part:None), and
//   the error is FormCloseNotAllowed ("The page cannot be closed at this time.") in every form that holds the RunModal call in the method
//   that has the asserterror, whatever the statement: plain, begin..end (any position, any number of statements), if with any operator,
//   operand order, else branch or nesting, RunModal in the then or the else branch, assigned or compared result, case, not, a procedure
//   argument, in Format, in a loop, and the static form Page.RunModal(Id); in the test method and in a local procedure alike. The
//   same RunModal one frame below (a local procedure called under the asserterror, also exit() of the result) leaves the handler error
//   (code Dialog) or the action error (TestWrapped:Dialog). The close allowed: always the handler or action error, trace H|Part:None|Page:OK.
//   Static form: when the close is allowed and the result of Page.RunModal(Id) is used (assigned, compared, an argument) the page got
//   the close action LookupCancel instead of OK (StaticAssign, StaticIf, StaticProcArg, BelowStaticAssign: Herr_Allowed); Page.RunModal(Id)
//   as a statement, in begin..end or with a record argument got OK.
// Not measured: a handler that closes the page without an error; a page whose OnQueryClosePage raises its own error.

table 59902 "LT MF Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 59903 "LT MF Trace"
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

page 59904 "LT MF Part"
{
    PageType = ListPart;
    SourceTable = "LT MF Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF Trace";
    begin
        T.Add('Part', CloseAction);
        exit(T.IsCloseAllowed('Part'));
    end;
}

page 59905 "LT MF Wksht"
{
    PageType = Worksheet;
    SourceTable = "LT MF Row";
    layout { area(Content) { part(Lines0; "LT MF Part") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() var T: Codeunit "LT MF Trace"; begin T.Mark('A'); Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

codeunit 59906 "LT MF Statement Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_Plain_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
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
    procedure Page_RunModal_Plain_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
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
    procedure Page_RunModal_Plain_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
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
    procedure Page_RunModal_BeginEndOne_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BeginEndOne_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndOne_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndFirst_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            P.RunModal();
            T.Mark('S2');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BeginEndFirst_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            P.RunModal();
            T.Mark('S2');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndFirst_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            P.RunModal();
            T.Mark('S2');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndLast_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            T.Mark('S1');
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'S1|H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BeginEndLast_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            T.Mark('S1');
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'S1|H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndLast_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            T.Mark('S1');
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'S1|H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndMiddle_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            T.Mark('S1');
            P.RunModal();
            T.Mark('S3');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'S1|H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BeginEndMiddle_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            T.Mark('S1');
            P.RunModal();
            T.Mark('S3');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'S1|H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndMiddle_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            T.Mark('S1');
            P.RunModal();
            T.Mark('S3');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'S1|H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndAssignFirst_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            Ok := true;
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BeginEndAssignFirst_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            Ok := true;
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndAssignFirst_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            Ok := true;
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndAssignResult_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            Act := P.RunModal();
            T.Mark('S2');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BeginEndAssignResult_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            Act := P.RunModal();
            T.Mark('S2');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BeginEndAssignResult_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            Act := P.RunModal();
            T.Mark('S2');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssignAct_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_AssignAct_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssignAct_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssignCompare_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Ok := P.RunModal() = Action::OK;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_AssignCompare_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Ok := P.RunModal() = Action::OK;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_AssignCompare_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Ok := P.RunModal() = Action::OK;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfEq_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() = Action::OK then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_IfEq_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() = Action::OK then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfEq_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() = Action::OK then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfNe_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() <> Action::Cancel then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_IfNe_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() <> Action::Cancel then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfNe_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() <> Action::Cancel then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfReversed_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Action::OK = P.RunModal() then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_IfReversed_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Action::OK = P.RunModal() then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfReversed_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Action::OK = P.RunModal() then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfVar_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() = Expected then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_IfVar_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() = Expected then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfVar_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() = Expected then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfElse_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() = Action::OK then
            T.Mark('Then')
        else
            T.Mark('Else');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_IfElse_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() = Action::OK then
            T.Mark('Then')
        else
            T.Mark('Else');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfElse_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if P.RunModal() = Action::OK then
            T.Mark('Then')
        else
            T.Mark('Else');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfNested_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Ok then
            if P.RunModal() = Action::OK then
                T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_IfNested_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Ok then
            if P.RunModal() = Action::OK then
                T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfNested_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Ok then
            if P.RunModal() = Action::OK then
                T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfThenCall_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Ok then
            P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_IfThenCall_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Ok then
            P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfThenCall_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Ok then
            P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfElseCall_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if not Ok then
            T.Mark('Then')
        else
            P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_IfElseCall_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if not Ok then
            T.Mark('Then')
        else
            P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfElseCall_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if not Ok then
            T.Mark('Then')
        else
            P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfThenBlock_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Ok then begin
            T.Mark('Then');
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Then|H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_IfThenBlock_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Ok then begin
            T.Mark('Then');
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Then|H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_IfThenBlock_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Ok then begin
            T.Mark('Then');
            P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Then|H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_Not_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if not (P.RunModal() = Action::OK) then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_Not_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if not (P.RunModal() = Action::OK) then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_Not_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if not (P.RunModal() = Action::OK) then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_Case_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror case P.RunModal() of
            Action::OK:
                T.Mark('OK');
            else
                T.Mark('Else');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_Case_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror case P.RunModal() of
            Action::OK:
                T.Mark('OK');
            else
                T.Mark('Else');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_Case_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror case P.RunModal() of
            Action::OK:
                T.Mark('OK');
            else
                T.Mark('Else');
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CaseBranchCall_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror case Ok of
            true:
                P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_CaseBranchCall_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror case Ok of
            true:
                P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CaseBranchCall_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror case Ok of
            true:
                P.RunModal();
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ProcArg_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Foo(P.RunModal());
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_ProcArg_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Foo(P.RunModal());
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ProcArg_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Foo(P.RunModal());
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ProcArgSecond_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Foo2(Bar(), P.RunModal());
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_ProcArgSecond_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Foo2(Bar(), P.RunModal());
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ProcArgSecond_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Foo2(Bar(), P.RunModal());
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CallBeforeInCondition_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Ok := FooBool(true) and (P.RunModal() = Action::OK);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_CallBeforeInCondition_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Ok := FooBool(true) and (P.RunModal() = Action::OK);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_CallBeforeInCondition_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Ok := FooBool(true) and (P.RunModal() = Action::OK);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_FormatArg_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Txt := Format(P.RunModal());
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_FormatArg_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Txt := Format(P.RunModal());
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_FormatArg_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Txt := Format(P.RunModal());
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_While_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror while P.RunModal() = Action::OK do
            T.Mark('Loop');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_While_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror while P.RunModal() = Action::OK do
            T.Mark('Loop');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_While_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror while P.RunModal() = Action::OK do
            T.Mark('Loop');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_Repeat_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror repeat
            T.Mark('Loop');
        until P.RunModal() <> Action::OK;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Loop|H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_Repeat_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror repeat
            T.Mark('Loop');
        until P.RunModal() <> Action::OK;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Loop|H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_Repeat_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror repeat
            T.Mark('Loop');
        until P.RunModal() <> Action::OK;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Loop|H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ForBody_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror for N := 1 to 2 do
            P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_ForBody_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror for N := 1 to 2 do
            P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_ForBody_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror for N := 1 to 2 do
            P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticPlain_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Page.RunModal(Page::"LT MF Wksht");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_StaticPlain_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Page.RunModal(Page::"LT MF Wksht");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticPlain_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Page.RunModal(Page::"LT MF Wksht");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticBeginEnd_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            Page.RunModal(Page::"LT MF Wksht");
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_StaticBeginEnd_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            Page.RunModal(Page::"LT MF Wksht");
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticBeginEnd_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror begin
            Page.RunModal(Page::"LT MF Wksht");
        end;
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticAssign_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Act := Page.RunModal(Page::"LT MF Wksht");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_StaticAssign_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Act := Page.RunModal(Page::"LT MF Wksht");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticAssign_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Act := Page.RunModal(Page::"LT MF Wksht");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticIf_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Page.RunModal(Page::"LT MF Wksht") = Action::OK then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_StaticIf_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Page.RunModal(Page::"LT MF Wksht") = Action::OK then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticIf_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if Page.RunModal(Page::"LT MF Wksht") = Action::OK then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticWithRecord_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Page.RunModal(Page::"LT MF Wksht", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_StaticWithRecord_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Page.RunModal(Page::"LT MF Wksht", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticWithRecord_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Page.RunModal(Page::"LT MF Wksht", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticProcArg_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Foo(Page.RunModal(Page::"LT MF Wksht"));
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_StaticProcArg_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Foo(Page.RunModal(Page::"LT MF Wksht"));
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_StaticProcArg_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Foo(Page.RunModal(Page::"LT MF Wksht"));
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowStatic_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunStaticBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BelowStatic_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunStaticBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowStatic_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunStaticBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowStaticAssign_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunStaticAssignBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BelowStaticAssign_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunStaticAssignBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowStaticAssign_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunStaticAssignBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowBeginEnd_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunBeginEndBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BelowBeginEnd_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunBeginEndBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowBeginEnd_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunBeginEndBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowIf_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunIfBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BelowIf_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunIfBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowIf_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunIfBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowAssignCompare_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunAssignCompareBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BelowAssignCompare_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunAssignCompareBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowAssignCompare_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunAssignCompareBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowProcArg_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunProcArgBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BelowProcArg_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunProcArgBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowProcArg_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror RunProcArgBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowExit_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Act := ExitBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BelowExit_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Act := ExitBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowExit_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror Act := ExitBelow();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowExitIf_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if ExitBelow() = Action::OK then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_BelowExitIf_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if ExitBelow() = Action::OK then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_BelowExitIf_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        asserterror if ExitBelow() = Action::OK then
            T.Mark('Then');
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcBeginEnd_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertBeginEndInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_InProcBeginEnd_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertBeginEndInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcBeginEnd_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertBeginEndInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcIf_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertIfInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_InProcIf_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertIfInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcIf_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertIfInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcAssignCompare_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertAssignCompareInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_InProcAssignCompare_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertAssignCompareInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcAssignCompare_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertAssignCompareInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcCase_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertCaseInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_InProcCase_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertCaseInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcCase_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertCaseInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcProcArg_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertProcArgInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_InProcProcArg_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertProcArgInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcProcArg_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertProcArgInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcStatic_HandlerError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertStaticInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Page_RunModal_InProcStatic_ActionError_CloseRefused()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(false, false);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertStaticInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Page_RunModal_InProcStatic_HandlerError_CloseAllowed()
    var
        Row: Record "LT MF Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF Wksht";
        Ok: Boolean;
        Act: Action;
        Expected: Action;
        Txt: Text;
        N: Integer;
    begin
        Row.DeleteAll();
        T.Reset(true, true);
        Row."No." := 'R1';
        Row.Insert();
        Ok := true;
        Expected := Action::OK;
        AssertStaticInProc();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    local procedure Foo(A: Action)
    begin
        T.Mark('Foo');
    end;

    local procedure Foo2(Count: Integer; A: Action)
    begin
        T.Mark('Foo2');
    end;

    local procedure Bar(): Integer
    begin
        exit(1);
    end;

    local procedure FooBool(B: Boolean): Boolean
    begin
        exit(B);
    end;

    local procedure RunStaticBelow()
    begin
        Page.RunModal(Page::"LT MF Wksht");
    end;

    local procedure RunStaticAssignBelow()
    var
        Act: Action;
    begin
        Act := Page.RunModal(Page::"LT MF Wksht");
    end;

    local procedure RunBeginEndBelow()
    var
        P: Page "LT MF Wksht";
    begin
        begin
            P.RunModal();
        end;
    end;

    local procedure RunIfBelow()
    var
        P: Page "LT MF Wksht";
    begin
        if P.RunModal() = Action::OK then
            T.Mark('Then');
    end;

    local procedure RunAssignCompareBelow()
    var
        P: Page "LT MF Wksht";
        Ok: Boolean;
    begin
        Ok := P.RunModal() = Action::OK;
    end;

    local procedure RunProcArgBelow()
    var
        P: Page "LT MF Wksht";
    begin
        Foo(P.RunModal());
    end;

    local procedure ExitBelow(): Action
    var
        P: Page "LT MF Wksht";
    begin
        exit(P.RunModal());
    end;

    local procedure AssertBeginEndInProc()
    var
        P: Page "LT MF Wksht";
    begin
        asserterror begin
            P.RunModal();
        end;
        T.Mark('AfterAssert');
    end;

    local procedure AssertIfInProc()
    var
        P: Page "LT MF Wksht";
    begin
        asserterror if P.RunModal() = Action::OK then
            T.Mark('Then');
        T.Mark('AfterAssert');
    end;

    local procedure AssertAssignCompareInProc()
    var
        P: Page "LT MF Wksht";
        Ok: Boolean;
    begin
        asserterror Ok := P.RunModal() = Action::OK;
        T.Mark('AfterAssert');
    end;

    local procedure AssertCaseInProc()
    var
        P: Page "LT MF Wksht";
    begin
        asserterror case P.RunModal() of
            Action::OK:
                T.Mark('OK');
            else
                T.Mark('Else');
        end;
        T.Mark('AfterAssert');
    end;

    local procedure AssertProcArgInProc()
    var
        P: Page "LT MF Wksht";
    begin
        asserterror Foo(P.RunModal());
        T.Mark('AfterAssert');
    end;

    local procedure AssertStaticInProc()
    begin
        asserterror Page.RunModal(Page::"LT MF Wksht");
        T.Mark('AfterAssert');
    end;

    [ModalPageHandler]
    procedure HErr(var Modal: TestPage "LT MF Wksht")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HAct(var Modal: TestPage "LT MF Wksht")
    begin
        T.Mark('H');
        Modal.RaiseErr.Invoke();
    end;

    var
        T: Codeunit "LT MF Trace";
}
