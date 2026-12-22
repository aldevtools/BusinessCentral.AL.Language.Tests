// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 52500-52515 (names LT MS ...)
// local object: host pages with a source table (Card, Document, Worksheet) with one to three parts that declare OnQueryClosePage and OnClosePage, and a trace of the order, are the subject; no shared fixture has them.
// Probe: al-runner issue 6924. A ModalPageHandler raises an error and the host page has parts that declare
//   OnQueryClosePage and OnClosePage. Which parts are asked in which order, with which close action, and which error the caller sees, for
//   every form of the call: P.RunModal() (VarPlain), Act := P.RunModal() (VarAct), P.LookupMode(true) then P.RunModal() (VarLookupStmt) or Act := P.RunModal()
//   (VarLookupAct), the static statement Page.RunModal(Id) (StaticStmt), the static form with its result used Act := Page.RunModal(Id)
//   (StaticAct), and Page.RunModal(Id, Rec) as a statement (StaticRecStmt) and with the result used (StaticRecAct).
//   Hosts: with a source table: Card RecS1 RecSS RecSSS RecNN RecSN, Document DocSS, Worksheet WkSS. Hosts without a source table: ModalLookupParts.al.
//   S = ListPart with a source table (A B C), N = CardPart without (X Y Z), in declared order. Configurations: every close allowed
//   (AllAllow), the first asked trigger refuses (AllRefuse), only the page refuses (PageRefuses), one part refuses (Part1Refuses,
//   Part2Refuses, Part3Refuses by declared position), parts 1 and 3 refuse (Part1And3Refuse). Every test asserts the error text and code
//   that the asserterror sees and the order of the triggers.
// Trace marks: H = the ModalPageHandler ran and raised, A = the page action ran and raised; they come first in every trace, so a refused
//   close that shows FormCloseNotAllowed also shows that the handler (and the action) ran before the close triggers.
// Area: order of the close triggers of the parts, the close action and the error of RunModal after a handler error.
// Result: measured on 27.5, 28.5 and 29.0 (the assertions are the same on all three). The parts are asked with None, the last declared part
//   first, and the walk stops at the first part that answers false; the page is asked only when every part answered true. This order
//   is the same in every form of the call, with and without LookupMode(true), for ListPart and CardPart parts in any mix, for hosts
//   with a source table: Card, Document and Worksheet (hosts without a source table: ModalLookupParts.al). Only the close action of the page differs: OK in the forms
//   P.RunModal(), Act := P.RunModal() and Page.RunModal(Id) (also with a record) as a statement; LookupCancel when the call is in lookup
//   mode (P.LookupMode(true), with or without the result) and for the static form with its result used (Act := Page.RunModal(Id), also with
//   a record). The parts always get None. When nothing refuses, the handler error stays (Handler failure, code Dialog) and the OnClosePage
//   triggers run after all OnQueryClosePage triggers in the same order (parts last declared first, then the page). A refusal anywhere gives
//   the error "The page cannot be closed at this time." with code FormCloseNotAllowed and no OnClosePage trigger runs.
// Not measured: more than 3 parts; part types other than ListPart and CardPart; hosts other than Card, Document and Worksheet with a source table; a trigger that
//   raises its own error; the RunModal in a procedure below the asserterror (see ModalFormsStatement.al).

table 52500 "LT MS Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 52501 "LT MS Trace"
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

page 52502 "LT MS Part A"
{
    PageType = ListPart;
    SourceTable = "LT MS Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('A', CloseAction);
        exit(T.IsCloseAllowed('A'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('AC');
    end;
}

page 52503 "LT MS Part B"
{
    PageType = ListPart;
    SourceTable = "LT MS Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('B', CloseAction);
        exit(T.IsCloseAllowed('B'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('BC');
    end;
}

page 52504 "LT MS Part C"
{
    PageType = ListPart;
    SourceTable = "LT MS Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('C', CloseAction);
        exit(T.IsCloseAllowed('C'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('CC');
    end;
}

page 52505 "LT MS Part X"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('X', CloseAction);
        exit(T.IsCloseAllowed('X'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('XC');
    end;

    var
        Dummy: Text;
}

page 52506 "LT MS Part Y"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('Y', CloseAction);
        exit(T.IsCloseAllowed('Y'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('YC');
    end;

    var
        Dummy: Text;
}

page 52507 "LT MS Part Z"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('Z', CloseAction);
        exit(T.IsCloseAllowed('Z'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('ZC');
    end;

    var
        Dummy: Text;
}

page 52508 "LT MS Host RecS1"
{
    PageType = Card;
    SourceTable = "LT MS Row";
    layout { area(Content) { part(P1; "LT MS Part A") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52509 "LT MS Host RecSS"
{
    PageType = Card;
    SourceTable = "LT MS Row";
    layout { area(Content) { part(P1; "LT MS Part A") { ApplicationArea = All; } part(P2; "LT MS Part B") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52510 "LT MS Host RecSSS"
{
    PageType = Card;
    SourceTable = "LT MS Row";
    layout { area(Content) { part(P1; "LT MS Part A") { ApplicationArea = All; } part(P2; "LT MS Part B") { ApplicationArea = All; } part(P3; "LT MS Part C") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52511 "LT MS Host RecNN"
{
    PageType = Card;
    SourceTable = "LT MS Row";
    layout { area(Content) { part(P1; "LT MS Part X") { ApplicationArea = All; } part(P2; "LT MS Part Y") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52512 "LT MS Host RecSN"
{
    PageType = Card;
    SourceTable = "LT MS Row";
    layout { area(Content) { part(P1; "LT MS Part A") { ApplicationArea = All; } part(P2; "LT MS Part X") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52513 "LT MS Host DocSS"
{
    PageType = Document;
    SourceTable = "LT MS Row";
    layout { area(Content) { part(P1; "LT MS Part A") { ApplicationArea = All; } part(P2; "LT MS Part B") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('PageC');
    end;
}

page 52514 "LT MS Host WkSS"
{
    PageType = Worksheet;
    SourceTable = "LT MS Row";
    layout { area(Content) { part(P1; "LT MS Part A") { ApplicationArea = All; } part(P2; "LT MS Part B") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MS Trace";
    begin
        T.Mark('PageC');
    end;
}

codeunit 52515 "LT MS Src Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllAllow_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllAllow_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllAllow_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllAllow_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllAllow_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host RecS1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:OK|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllAllow_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecS1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllAllow_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host RecS1", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:OK|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllAllow_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecS1", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllRefuse_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllRefuse_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllRefuse_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllRefuse_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecS1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllRefuse_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecS1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllRefuse_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecS1", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_AllRefuse_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecS1", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_PageRefuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_PageRefuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_PageRefuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('A');
        asserterror Page.RunModal(Page::"LT MS Host RecS1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_PageRefuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('A');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecS1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_PageRefuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('A');
        asserterror Page.RunModal(Page::"LT MS Host RecS1", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_PageRefuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('A');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecS1", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_Part1Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_Part1Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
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
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_Part1Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Page.RunModal(Page::"LT MS Host RecS1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_Part1Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecS1");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_Part1Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Page.RunModal(Page::"LT MS Host RecS1", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecS1')]
    procedure RecS1_Part1Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecS1";
        Act: Action;
    begin
        T.Reset('Page');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecS1", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_PageRefuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_PageRefuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_PageRefuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_PageRefuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_PageRefuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_PageRefuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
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
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllAllow_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllAllow_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllAllow_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllAllow_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllAllow_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllAllow_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllAllow_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllAllow_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,B,C');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel|CC|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllRefuse_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllRefuse_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllRefuse_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllRefuse_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllRefuse_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllRefuse_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_AllRefuse_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_PageRefuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_PageRefuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_PageRefuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_PageRefuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_PageRefuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_PageRefuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('A,B,C');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,B,C');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part2Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part2Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part2Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part2Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part2Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part2Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,C');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part3Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part3Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part3Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part3Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part3Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part3Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part3Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part3Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1And3Refuse_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1And3Refuse_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1And3Refuse_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1And3Refuse_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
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
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1And3Refuse_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1And3Refuse_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1And3Refuse_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSSS')]
    procedure RecSSS_Part1And3Refuse_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllAllow_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllAllow_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllAllow_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllAllow_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllAllow_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllAllow_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllAllow_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllAllow_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,X,Y');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel|YC|XC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllRefuse_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllRefuse_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllRefuse_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllRefuse_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllRefuse_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllRefuse_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_AllRefuse_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_PageRefuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_PageRefuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_PageRefuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('X,Y');
        asserterror Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_PageRefuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('X,Y');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_PageRefuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('X,Y');
        asserterror Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_PageRefuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('X,Y');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part1Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part1Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part1Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part1Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part1Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part1Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,Y');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part2Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part2Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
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
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part2Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part2Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part2Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecNN')]
    procedure RecNN_Part2Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecNN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecNN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllAllow_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllAllow_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllAllow_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllAllow_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllAllow_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllAllow_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllAllow_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllAllow_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,A,X');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel|XC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllRefuse_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllRefuse_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllRefuse_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllRefuse_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllRefuse_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllRefuse_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_AllRefuse_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_PageRefuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_PageRefuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_PageRefuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('A,X');
        asserterror Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_PageRefuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('A,X');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_PageRefuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('A,X');
        asserterror Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_PageRefuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('A,X');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part1Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part1Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part1Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part1Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part1Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part1Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,X');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part2Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part2Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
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
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part2Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part2Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part2Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSN')]
    procedure RecSN_Part2Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host RecSN";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host RecSN", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllAllow_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllAllow_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllAllow_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllAllow_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllAllow_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllAllow_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllAllow_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllAllow_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllRefuse_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllRefuse_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllRefuse_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllRefuse_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllRefuse_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllRefuse_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_AllRefuse_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_PageRefuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_PageRefuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_PageRefuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_PageRefuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_PageRefuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_PageRefuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part1Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part1Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part1Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part1Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part1Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part1Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part2Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part2Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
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
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part2Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part2Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part2Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrDocSS')]
    procedure DocSS_Part2Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host DocSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host DocSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllAllow_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllAllow_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllAllow_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllAllow_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllAllow_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllAllow_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllAllow_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllAllow_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllRefuse_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllRefuse_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllRefuse_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllRefuse_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllRefuse_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllRefuse_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllRefuse_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_AllRefuse_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_PageRefuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_PageRefuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_PageRefuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_PageRefuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_PageRefuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_PageRefuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_PageRefuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('A,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part1Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part1Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part1Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part1Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part1Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part1Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part1Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part1Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,B');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part2Refuses_VarPlain()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part2Refuses_VarAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part2Refuses_VarLookupStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part2Refuses_VarLookupAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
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
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part2Refuses_StaticStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part2Refuses_StaticAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part2Refuses_StaticRecStmt()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrWkSS')]
    procedure WkSS_Part2Refuses_StaticRecAct()
    var
        Row: Record "LT MS Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MS Host WkSS";
        Act: Action;
    begin
        T.Reset('Page,A');
        asserterror Act := Page.RunModal(Page::"LT MS Host WkSS", Row);
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HErrRecS1(var Modal: TestPage "LT MS Host RecS1")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrRecSS(var Modal: TestPage "LT MS Host RecSS")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrRecSSS(var Modal: TestPage "LT MS Host RecSSS")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrRecNN(var Modal: TestPage "LT MS Host RecNN")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrRecSN(var Modal: TestPage "LT MS Host RecSN")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrDocSS(var Modal: TestPage "LT MS Host DocSS")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure HErrWkSS(var Modal: TestPage "LT MS Host WkSS")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    var
        T: Codeunit "LT MS Trace";
}
