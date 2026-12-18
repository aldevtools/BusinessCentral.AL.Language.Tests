// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 59902-59906 and test codeunit 59906 (names LT MF ...)
// Probe: al-runner issue 6924, runner PR 10934 review round 2. ModalCloseErrorOrigin.al found that a refused modal close raises
//   FormCloseNotAllowed when the asserterror statement itself holds the RunModal call, else the handler's (or the action's) error stays. This
//   file measures the statement forms: begin..end with one and with several statements (RunModal first, middle, last, after an assignment),
//   if with = <> and reversed operands, a comparison with a variable, else branch, nested if, RunModal in the then or the else branch,
//   an assigned comparison, case (on the result and with RunModal in a branch), not, the result as the argument of a procedure (first and
//   second argument, after another call), in a Format call, while, repeat and for loops, the static form Page.RunModal(Id) (plain, in
//   begin..end, assigned, in an if, with a record, as an argument), the same forms one frame below the asserterror (a local procedure that
//   holds the RunModal), and the asserterror with those forms inside a local procedure. Each form with a handler error and a close refused,
//   an action error and a close refused, and a handler error and the close allowed. Trace: Part / Page with the CloseAction each got; Then,
//   Else, Loop, S1..S3 mark statements of the form; AfterAssert marks the code after an asserterror inside a procedure.
// Area: error of RunModal after the modal page raised an error, by statement form.
// Result: measured on 27.5, 28.5 and 29.0 (identical). Close refused: the part answers false, the page is not asked (trace Part:None), and
//   the error is FormCloseNotAllowed ("The page cannot be closed at this time.") in every form that holds the RunModal call in the method
//   that has the asserterror, whatever the statement: plain, begin..end (any position, any number of statements), if with any operator,
//   operand order, else branch or nesting, RunModal in the then or the else branch, assigned or compared result, case, not, a procedure
//   argument, in Format, in a loop, and the static form Page.RunModal(Id); in the test method and in a local procedure alike. The
//   same RunModal one frame below (a local procedure called under the asserterror, also exit() of the result) leaves the handler error
//   (code Dialog) or the action error (TestWrapped:Dialog). The close allowed: always the handler or action error, trace Part:None|Page:OK.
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
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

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
    procedure Plain_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Plain_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Plain_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndOne_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BeginEndOne_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndOne_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndFirst_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BeginEndFirst_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndFirst_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndLast_Herr_Refused()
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
        Observer.Expect('trace', 'S1|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BeginEndLast_Aerr_Refused()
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
        Observer.Expect('trace', 'S1|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndLast_Herr_Allowed()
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
        Observer.Expect('trace', 'S1|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndMiddle_Herr_Refused()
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
        Observer.Expect('trace', 'S1|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BeginEndMiddle_Aerr_Refused()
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
        Observer.Expect('trace', 'S1|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndMiddle_Herr_Allowed()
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
        Observer.Expect('trace', 'S1|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndAssignFirst_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BeginEndAssignFirst_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndAssignFirst_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndAssignResult_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BeginEndAssignResult_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BeginEndAssignResult_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure AssignAct_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AssignAct_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure AssignAct_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure AssignCompare_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AssignCompare_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure AssignCompare_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfEq_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure IfEq_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfEq_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfNe_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure IfNe_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfNe_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfReversed_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure IfReversed_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfReversed_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfVar_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure IfVar_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfVar_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfElse_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure IfElse_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfElse_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfNested_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure IfNested_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfNested_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfThenCall_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure IfThenCall_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfThenCall_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfElseCall_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure IfElseCall_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfElseCall_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfThenBlock_Herr_Refused()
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
        Observer.Expect('trace', 'Then|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure IfThenBlock_Aerr_Refused()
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
        Observer.Expect('trace', 'Then|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure IfThenBlock_Herr_Allowed()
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
        Observer.Expect('trace', 'Then|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Not_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Not_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Not_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Case_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Case_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Case_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure CaseBranchCall_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure CaseBranchCall_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure CaseBranchCall_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure ProcArg_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure ProcArg_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure ProcArg_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure ProcArgSecond_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure ProcArgSecond_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure ProcArgSecond_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure CallBeforeInCondition_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure CallBeforeInCondition_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure CallBeforeInCondition_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure FormatArg_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure FormatArg_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure FormatArg_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure While_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure While_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure While_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Repeat_Herr_Refused()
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
        Observer.Expect('trace', 'Loop|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure Repeat_Aerr_Refused()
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
        Observer.Expect('trace', 'Loop|Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure Repeat_Herr_Allowed()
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
        Observer.Expect('trace', 'Loop|Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure ForBody_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure ForBody_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure ForBody_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticPlain_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure StaticPlain_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticPlain_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticBeginEnd_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure StaticBeginEnd_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticBeginEnd_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticAssign_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure StaticAssign_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticAssign_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticIf_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure StaticIf_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticIf_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticWithRecord_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure StaticWithRecord_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticWithRecord_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticProcArg_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure StaticProcArg_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure StaticProcArg_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowStatic_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BelowStatic_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowStatic_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowStaticAssign_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BelowStaticAssign_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowStaticAssign_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowBeginEnd_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BelowBeginEnd_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowBeginEnd_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowIf_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BelowIf_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowIf_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowAssignCompare_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BelowAssignCompare_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowAssignCompare_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowProcArg_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BelowProcArg_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowProcArg_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowExit_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BelowExit_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowExit_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowExitIf_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure BelowExitIf_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure BelowExitIf_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcBeginEnd_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure InProcBeginEnd_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcBeginEnd_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcIf_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure InProcIf_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcIf_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcAssignCompare_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure InProcAssignCompare_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcAssignCompare_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcCase_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure InProcCase_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcCase_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcProcArg_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure InProcProcArg_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcProcArg_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcStatic_Herr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure InProcStatic_Aerr_Refused()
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
        Observer.Expect('trace', 'Part:None|AfterAssert');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure InProcStatic_Herr_Allowed()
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
        Observer.Expect('trace', 'Part:None|Page:OK|AfterAssert');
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
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HAct(var Modal: TestPage "LT MF Wksht")
    begin
        Modal.RaiseErr.Invoke();
    end;

    var
        T: Codeunit "LT MF Trace";
}
