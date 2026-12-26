// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 59946-59950 and test codeunit 59950 (names LT MF W ...)
// local object: a worksheet page with a refusing part, actions that write and raise, and a trace of the close triggers are the subject; no shared fixture has them.
// Probe: al-runner issue 6924. The error of RunModal and the close trace when the handler, the page action
//   or the close trigger of a part writes a row. A handler that inserts a row and then raises (HerrWrite) or with a Commit in between
//   (HerrWriteCommit); an action that inserts and raises (AerrWrite, AerrWriteCommit), the handler invoking it; a part whose OnQueryClosePage
//   inserts a row (CloseWrites); the handlers that write nothing (HerrN, AerrN) as the neighbor. A row inserted before the RunModal without
//   a Commit (PreNoCommit), with a Commit (PreCommit), none (NoPre). Close refused and allowed, direct under the asserterror and one frame
//   below (Proc). Observed after the asserterror: whether the rows PRE, H1 (handler), A1 (action), CL (close trigger) exist, and the count.
// Trace marks: H = the ModalPageHandler ran and raised, A = the page action ran and raised; they come first in every trace, so a refused
//   close that shows FormCloseNotAllowed also shows that the handler (and the action) ran before the close triggers.
// Area: error of RunModal after a handler error when a write happened in the transaction.
// Result: measured on 27.5, 28.5 and 29.0 (identical). A write changes neither the error (text, code) nor the close trace in any cell:
//   the same as the neighbor without writes (refused: FormCloseNotAllowed direct, the handler or action error one frame below; allowed: the
//   handler or action error; trace H|Part:None or H|Part:None|Page:OK). The asserterror rolls back every uncommitted write of the test:
//   PRE (without Commit), H1, A1 and CL do not exist afterwards; PRE with a Commit before the RunModal stays, and so do H1 and A1 when the
//   handler or the action committed before it raised (HerrWriteCommit, AerrWriteCommit: count 1).
// Not measured: a Commit in a close trigger.

table 59946 "LT MF W Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 59947 "LT MF W Trace"
{
    SingleInstance = true;

    procedure Reset(PageOk: Boolean; PartOk: Boolean; WriteOnClose: Boolean)
    begin
        Trace := '';
        AllowPage := PageOk;
        AllowPart := PartOk;
        WriteInClose := WriteOnClose;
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

    procedure WritesOnClose(): Boolean
    begin
        exit(WriteInClose);
    end;

    var
        Trace: Text;
        AllowPage: Boolean;
        AllowPart: Boolean;
        WriteInClose: Boolean;
}

page 59948 "LT MF W Part"
{
    PageType = ListPart;
    SourceTable = "LT MF W Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF W Trace";
        R: Record "LT MF W Row";
    begin
        T.Add('Part', CloseAction);
        if T.WritesOnClose() then begin
            R."No." := 'CL';
            R.Insert();
        end;
        exit(T.IsCloseAllowed('Part'));
    end;
}

page 59949 "LT MF W Wksht"
{
    PageType = Worksheet;
    SourceTable = "LT MF W Row";
    layout { area(Content) { part(Lines0; "LT MF W Part") { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(RaiseErr) { ApplicationArea = All; trigger OnAction() var T: Codeunit "LT MF W Trace"; begin T.Mark('A'); Error('Page failure'); end; }
            action(WriteCommitErr)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    T: Codeunit "LT MF W Trace";
                    R: Record "LT MF W Row";
                begin
                    R."No." := 'A1';
                    R.Insert();
                    Commit();
                    T.Mark('A');
                    Error('Page failure');
                end;
            }
            action(WriteErr)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    T: Codeunit "LT MF W Trace";
                    R: Record "LT MF W Row";
                begin
                    R."No." := 'A1';
                    R.Insert();
                    T.Mark('A');
                    Error('Page failure');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF W Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

codeunit 59950 "LT MF Writes Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Refused_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Refused_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Refused_PreNoCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Refused_PreNoCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Refused_PreCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Refused_PreCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Allowed_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Allowed_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Allowed_PreNoCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Allowed_PreNoCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Allowed_PreCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure HerrNoWrite_Allowed_PreCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Refused_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Refused_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Refused_PreNoCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Refused_PreNoCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Refused_PreCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Refused_PreCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Allowed_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Allowed_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Allowed_PreNoCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Allowed_PreNoCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Allowed_PreCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HWriteErr')]
    procedure HerrWrite_Allowed_PreCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Refused_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Refused_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Refused_PreNoCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Refused_PreNoCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Refused_PreCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Refused_PreCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Allowed_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Allowed_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Allowed_PreNoCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Allowed_PreNoCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Allowed_PreCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAct')]
    procedure AerrNoWrite_Allowed_PreCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Refused_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Refused_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Refused_PreNoCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Refused_PreNoCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Refused_PreCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Refused_PreCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Allowed_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Allowed_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Allowed_PreNoCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Allowed_PreNoCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Allowed_PreCommit_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActWrite')]
    procedure AerrWrite_Allowed_PreCommit_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        Row."No." := 'PRE';
        Row.Insert();
        Commit();
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'Yes');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCommitErr')]
    procedure HerrWriteCommit_Refused_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'Yes');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCommitErr')]
    procedure HerrWriteCommit_Refused_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'Yes');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCommitErr')]
    procedure HerrWriteCommit_Allowed_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'Yes');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCommitErr')]
    procedure HerrWriteCommit_Allowed_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'Yes');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActCommit')]
    procedure AerrWriteCommit_Refused_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'Yes');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActCommit')]
    procedure AerrWriteCommit_Refused_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'Yes');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActCommit')]
    procedure AerrWriteCommit_Allowed_NoPre_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'Yes');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HActCommit')]
    procedure AerrWriteCommit_Allowed_NoPre_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, false);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Page failure');
        Observer.Expect('run|code', 'TestWrapped:Dialog');
        Observer.Expect('trace', 'H|A|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'Yes');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure CloseWrites_Refused_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure CloseWrites_Refused_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(false, false, true);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure CloseWrites_Allowed_Direct()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure CloseWrites_Allowed_Proc()
    var
        Row: Record "LT MF W Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF W Wksht";
    begin
        Row.DeleteAll();
        Commit();
        T.Reset(true, true, true);
        asserterror RunIt();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre', Format(Row.Get('PRE')));
        Observer.Observe('handler row', Format(Row.Get('H1')));
        Observer.Observe('action row', Format(Row.Get('A1')));
        Observer.Observe('close row', Format(Row.Get('CL')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Part:None|Page:OK');
        Observer.Expect('pre', 'No');
        Observer.Expect('handler row', 'No');
        Observer.Expect('action row', 'No');
        Observer.Expect('close row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    local procedure RunIt()
    var
        P: Page "LT MF W Wksht";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErr(var Modal: TestPage "LT MF W Wksht")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HWriteErr(var Modal: TestPage "LT MF W Wksht")
    var
        R: Record "LT MF W Row";
    begin
        T.Mark('H');
        R."No." := 'H1';
        R.Insert();
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HCommitErr(var Modal: TestPage "LT MF W Wksht")
    var
        R: Record "LT MF W Row";
    begin
        T.Mark('H');
        R."No." := 'H1';
        R.Insert();
        Commit();
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HActCommit(var Modal: TestPage "LT MF W Wksht")
    begin
        T.Mark('H');
        Modal.WriteCommitErr.Invoke();
    end;

    [ModalPageHandler]
    procedure HAct(var Modal: TestPage "LT MF W Wksht")
    begin
        T.Mark('H');
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure HActWrite(var Modal: TestPage "LT MF W Wksht")
    begin
        T.Mark('H');
        Modal.WriteErr.Invoke();
    end;

    var
        T: Codeunit "LT MF W Trace";
}
