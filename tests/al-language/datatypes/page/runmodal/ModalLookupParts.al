// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 52480-52498 (names LT ML ...)
// local object: host pages (Card) with one to three parts that declare OnQueryClosePage and OnClosePage, and a trace of the order, are the subject; no shared fixture has them.
// Probe: al-runner issue 6924. A ModalPageHandler raises an error and the host page has parts that declare
//   OnQueryClosePage and OnClosePage. Which parts are asked in which order, with which close action, and which error the caller sees, for
//   every form of the call: P.RunModal() (VarPlain), Act := P.RunModal() (VarAct), P.LookupMode(true) then P.RunModal() (VarLookupStmt) or Act := P.RunModal()
//   (VarLookupAct), the static statement Page.RunModal(Id) (StaticStmt), the static form with its result used Act := Page.RunModal(Id)
//   (StaticAct).
//   Hosts: Card without a source table with 1, 2 and 3 parts (S1 N1 SS NN SN NS SSS NNN SNS NSN). Hosts with a source table: ModalLookupPartsSrc.al.
//   S = ListPart with a source table (A B C), N = CardPart without (X Y Z), in declared order. Configurations: every close allowed
//   (AllAllow), the first asked trigger refuses (AllRefuse), only the page refuses (PageRefuses), one part refuses (Part1Refuses,
//   Part2Refuses, Part3Refuses by declared position), parts 1 and 3 refuse (Part1And3Refuse). Every test asserts the error text and code
//   that the asserterror sees and the order of the triggers.
// Trace marks: H = the ModalPageHandler ran and raised, A = the page action ran and raised; they come first in every trace, so a refused
//   close that shows FormCloseNotAllowed also shows that the handler (and the action) ran before the close triggers.
// Area: order of the close triggers of the parts, the close action and the error of RunModal after a handler error.
// Result: measured on 27.5, 28.5 and 29.0 (the assertions are the same on all three). The parts are asked with None, the last declared part
//   first, and the walk stops at the first part that answers false; the page is asked only when every part answered true. This order
//   is the same in every form of the call, with and without LookupMode(true), for ListPart and CardPart parts in any mix, for Card hosts
//   without a source table (hosts with a source table: ModalLookupPartsSrc.al). Only the close action of the page differs: OK in the forms
//   P.RunModal(), Act := P.RunModal() and Page.RunModal(Id) (also with a record) as a statement; LookupCancel when the call is in lookup
//   mode (P.LookupMode(true), with or without the result) and for the static form with its result used (Act := Page.RunModal(Id), also with
//   a record). The parts always get None. When nothing refuses, the handler error stays (Handler failure, code Dialog) and the OnClosePage
//   triggers run after all OnQueryClosePage triggers in the same order (parts last declared first, then the page). A refusal anywhere gives
//   the error "The page cannot be closed at this time." with code FormCloseNotAllowed and no OnClosePage trigger runs.
// Not measured: more than 3 parts; part types other than ListPart and CardPart; hosts without a source table other than Card (a Document or Worksheet host without a source table); a trigger that
//   raises its own error; the RunModal in a procedure below the asserterror (see ModalFormsStatement.al).

table 52480 "LT ML Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 52481 "LT ML Trace"
{
    SingleInstance = true;

    procedure Reset(AllowedSources: Text)
    begin
        Trace := '';
        Allowed := ',' + AllowedSources + ',';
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
        exit(StrPos(Allowed, ',' + Source + ',') > 0);
    end;

    var
        Trace: Text;
        Allowed: Text;
}

page 52482 "LT ML Part A"
{
    PageType = ListPart;
    SourceTable = "LT ML Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('A', CloseAction);
        exit(T.IsCloseAllowed('A'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('AC');
    end;
}

page 52483 "LT ML Part B"
{
    PageType = ListPart;
    SourceTable = "LT ML Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('B', CloseAction);
        exit(T.IsCloseAllowed('B'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('BC');
    end;
}

page 52484 "LT ML Part C"
{
    PageType = ListPart;
    SourceTable = "LT ML Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('C', CloseAction);
        exit(T.IsCloseAllowed('C'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('CC');
    end;
}

page 52485 "LT ML Part X"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('X', CloseAction);
        exit(T.IsCloseAllowed('X'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('XC');
    end;

    var
        Dummy: Text;
}

page 52486 "LT ML Part Y"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Y', CloseAction);
        exit(T.IsCloseAllowed('Y'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('YC');
    end;

    var
        Dummy: Text;
}

page 52487 "LT ML Part Z"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Z', CloseAction);
        exit(T.IsCloseAllowed('Z'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('ZC');
    end;

    var
        Dummy: Text;
}

page 52488 "LT ML Host S1"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part A") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52489 "LT ML Host N1"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part X") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52490 "LT ML Host SS"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part A") { ApplicationArea = All; } part(P2; "LT ML Part B") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52491 "LT ML Host NN"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part X") { ApplicationArea = All; } part(P2; "LT ML Part Y") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52492 "LT ML Host SN"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part A") { ApplicationArea = All; } part(P2; "LT ML Part X") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52493 "LT ML Host NS"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part X") { ApplicationArea = All; } part(P2; "LT ML Part A") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52494 "LT ML Host SSS"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part A") { ApplicationArea = All; } part(P2; "LT ML Part B") { ApplicationArea = All; } part(P3; "LT ML Part C") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52495 "LT ML Host NNN"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part X") { ApplicationArea = All; } part(P2; "LT ML Part Y") { ApplicationArea = All; } part(P3; "LT ML Part Z") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52496 "LT ML Host SNS"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part A") { ApplicationArea = All; } part(P2; "LT ML Part X") { ApplicationArea = All; } part(P3; "LT ML Part B") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52497 "LT ML Host NSN"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT ML Part X") { ApplicationArea = All; } part(P2; "LT ML Part A") { ApplicationArea = All; } part(P3; "LT ML Part Y") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT ML Trace";
    begin
        T.Mark('PageC');
    end;
}

codeunit 52498 "LT ML NoSrc Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:OK|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:OK|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT ML Host S1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:OK|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT ML Host S1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host S1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host S1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('A');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('A');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('A');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('A');
        asserterror Page.RunModal(Page::"LT ML Host S1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('A');
        asserterror Act := Page.RunModal(Page::"LT ML Host S1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Page.RunModal(Page::"LT ML Host S1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrS1')]
    procedure S1_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host S1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Act := Page.RunModal(Page::"LT ML Host S1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|Page:OK|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|Page:OK|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|Page:LookupCancel|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|Page:LookupCancel|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Page.RunModal(Page::"LT ML Host N1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|Page:OK|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := Page.RunModal(Page::"LT ML Host N1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|Page:LookupCancel|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host N1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host N1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('X');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('X');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('X');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('X');
        asserterror Page.RunModal(Page::"LT ML Host N1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('X');
        asserterror Act := Page.RunModal(Page::"LT ML Host N1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Page.RunModal(Page::"LT ML Host N1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrN1')]
    procedure N1_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host N1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Act := Page.RunModal(Page::"LT ML Host N1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('A,B');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('A,B');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Act := Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,B');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,B');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part2Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part2Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part2Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part2Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT ML Host SS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Act := Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('X,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('X,Y');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('X,Y');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('X,Y');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('X,Y');
        asserterror Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('X,Y');
        asserterror Act := Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Act := Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part2Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part2Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part2Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part2Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := Page.RunModal(Page::"LT ML Host NN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Act := Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('A,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('A,X');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('A,X');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('A,X');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('A,X');
        asserterror Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('A,X');
        asserterror Act := Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part2Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part2Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part2Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part2Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT ML Host SN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|X:None|Page:OK|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|X:None|Page:OK|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|X:None|Page:LookupCancel|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|X:None|Page:LookupCancel|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        asserterror Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|X:None|Page:OK|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        asserterror Act := Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|X:None|Page:LookupCancel|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('X,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('X,A');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('X,A');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('X,A');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('X,A');
        asserterror Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('X,A');
        asserterror Act := Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part2Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part2Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part2Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part2Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NS";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := Page.RunModal(Page::"LT ML Host NS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        asserterror Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        asserterror Act := Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        asserterror Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        asserterror Act := Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        asserterror Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        asserterror Act := Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part2Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part2Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part2Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        asserterror Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part2Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        asserterror Act := Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part3Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part3Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part3Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part3Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part3Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part3Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1And3Refuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1And3Refuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1And3Refuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1And3Refuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1And3Refuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1And3Refuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT ML Host SSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y,Z');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:OK|ZC|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y,Z');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:OK|ZC|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y,Z');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:LookupCancel|ZC|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y,Z');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:LookupCancel|ZC|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y,Z');
        asserterror Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:OK|ZC|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y,Z');
        asserterror Act := Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:LookupCancel|ZC|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('X,Y,Z');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('X,Y,Z');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('X,Y,Z');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('X,Y,Z');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('X,Y,Z');
        asserterror Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('X,Y,Z');
        asserterror Act := Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y,Z');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y,Z');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y,Z');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y,Z');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y,Z');
        asserterror Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y,Z');
        asserterror Act := Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part2Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Z');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part2Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Z');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Z');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Z');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part2Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Z');
        asserterror Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part2Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Z');
        asserterror Act := Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part3Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part3Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part3Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part3Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part3Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part3Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Act := Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1And3Refuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1And3Refuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1And3Refuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1And3Refuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1And3Refuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1And3Refuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Act := Page.RunModal(Page::"LT ML Host NNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:OK|BC|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X,B');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:OK|BC|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X,B');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:LookupCancel|BC|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X,B');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:LookupCancel|BC|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X,B');
        asserterror Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:OK|BC|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X,B');
        asserterror Act := Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:LookupCancel|BC|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('A,X,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('A,X,B');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('A,X,B');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('A,X,B');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('A,X,B');
        asserterror Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('A,X,B');
        asserterror Act := Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X,B');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X,B');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X,B');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X,B');
        asserterror Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X,B');
        asserterror Act := Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part2Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part2Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part2Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part2Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part3Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part3Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part3Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part3Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part3Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part3Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Act := Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1And3Refuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1And3Refuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1And3Refuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1And3Refuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1And3Refuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1And3Refuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host SNS";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := Page.RunModal(Page::"LT ML Host SNS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllAllow_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:OK|YC|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllAllow_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A,Y');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:OK|YC|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllAllow_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A,Y');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:LookupCancel|YC|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllAllow_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A,Y');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:LookupCancel|YC|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllAllow_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A,Y');
        asserterror Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:OK|YC|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllAllow_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A,Y');
        asserterror Act := Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:LookupCancel|YC|AC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllRefuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllRefuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllRefuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllRefuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllRefuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_PageRefuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('X,A,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_PageRefuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('X,A,Y');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('X,A,Y');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_PageRefuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('X,A,Y');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_PageRefuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('X,A,Y');
        asserterror Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_PageRefuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('X,A,Y');
        asserterror Act := Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A,Y');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A,Y');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A,Y');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A,Y');
        asserterror Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A,Y');
        asserterror Act := Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part2Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part2Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part2Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part2Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Act := Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part3Refuses_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part3Refuses_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part3Refuses_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part3Refuses_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part3Refuses_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        asserterror Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part3Refuses_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,X,A');
        asserterror Act := Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1And3Refuse_VarPlain()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1And3Refuse_VarAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1And3Refuse_VarLookupStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1And3Refuse_VarLookupAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1And3Refuse_StaticStmt()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1And3Refuse_StaticAct()
    var
        Row: Record "LT ML Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT ML Host NSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT ML Host NSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HErrS1(var Modal: TestPage "LT ML Host S1")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrN1(var Modal: TestPage "LT ML Host N1")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrSS(var Modal: TestPage "LT ML Host SS")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrNN(var Modal: TestPage "LT ML Host NN")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrSN(var Modal: TestPage "LT ML Host SN")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrNS(var Modal: TestPage "LT ML Host NS")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrSSS(var Modal: TestPage "LT ML Host SSS")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrNNN(var Modal: TestPage "LT ML Host NNN")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrSNS(var Modal: TestPage "LT ML Host SNS")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrNSN(var Modal: TestPage "LT ML Host NSN")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    var
        T: Codeunit "LT ML Trace";
}
