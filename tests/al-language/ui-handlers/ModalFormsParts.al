// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 59910-59929 and test codeunit 59929 (names LT MF P ...)
// Probe: al-runner issue 6924, runner PR 10934 review round 2. A ModalPageHandler raises an error and the host page has parts that declare
//   OnQueryClosePage. Which parts are asked, in which order, and which error RunModal raises, for a host without a source table with 2 and 3
//   parts (parts with a source table: ListPart, A B C; parts without: CardPart, X Y Z; every mix and order, host names SS, NN, SN, NS, SSS, NNN,
//   SNS, NSN, SSN, NNS: S = part with source table, N = part without, in declared order), and a host with a source table with 2 parts (RecSS).
//   Configurations: every close allowed, every close refused, only the page refuses, one part refuses (each position), parts 1 and 3 refuse.
//   Direct: asserterror P.RunModal() in the test; Proc: the RunModal in a local procedure called under the asserterror.
// Area: order of the close triggers of the parts and error of RunModal after a handler error.
// Result: measured on 27.5, 28.5 and 29.0 (identical). The parts are asked with None, the last declared part first, and the walk stops at
//   the first part that answers false (trace e.g. C:None|B:None|A:None, or C:None alone); the page is asked with OK only when every part
//   answered true (Page:OK is the last entry). The page refusing alone gives all parts and then Page:OK. A refused close is FormCloseNotAllowed
//   under a direct asserterror and the handler error (Dialog) when the RunModal is one frame below. The same for hosts with and without a
//   source table, parts with and without a source table, in any mix and order, 2 and 3 parts.
// Not measured: more than 3 parts; parts that are not ListPart or CardPart; a part with an OnQueryClosePage that raises an error.

table 59910 "LT MF P Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 59911 "LT MF P Trace"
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

page 59912 "LT MF P Part A"
{
    PageType = ListPart;
    SourceTable = "LT MF P Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('A', CloseAction);
        exit(T.IsCloseAllowed('A'));
    end;
}

page 59913 "LT MF P Part B"
{
    PageType = ListPart;
    SourceTable = "LT MF P Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('B', CloseAction);
        exit(T.IsCloseAllowed('B'));
    end;
}

page 59914 "LT MF P Part C"
{
    PageType = ListPart;
    SourceTable = "LT MF P Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('C', CloseAction);
        exit(T.IsCloseAllowed('C'));
    end;
}

page 59915 "LT MF P Part X"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('X', CloseAction);
        exit(T.IsCloseAllowed('X'));
    end;

    var
        Dummy: Text;
}

page 59916 "LT MF P Part Y"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Y', CloseAction);
        exit(T.IsCloseAllowed('Y'));
    end;

    var
        Dummy: Text;
}

page 59917 "LT MF P Part Z"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Z', CloseAction);
        exit(T.IsCloseAllowed('Z'));
    end;

    var
        Dummy: Text;
}

page 59918 "LT MF P Host SS"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part A") { ApplicationArea = All; } part(P2; "LT MF P Part B") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59919 "LT MF P Host NN"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part X") { ApplicationArea = All; } part(P2; "LT MF P Part Y") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59920 "LT MF P Host SN"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part A") { ApplicationArea = All; } part(P2; "LT MF P Part X") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59921 "LT MF P Host NS"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part X") { ApplicationArea = All; } part(P2; "LT MF P Part A") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59922 "LT MF P Host SSS"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part A") { ApplicationArea = All; } part(P2; "LT MF P Part B") { ApplicationArea = All; } part(P3; "LT MF P Part C") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59923 "LT MF P Host NNN"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part X") { ApplicationArea = All; } part(P2; "LT MF P Part Y") { ApplicationArea = All; } part(P3; "LT MF P Part Z") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59924 "LT MF P Host SNS"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part A") { ApplicationArea = All; } part(P2; "LT MF P Part X") { ApplicationArea = All; } part(P3; "LT MF P Part B") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59925 "LT MF P Host NSN"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part X") { ApplicationArea = All; } part(P2; "LT MF P Part A") { ApplicationArea = All; } part(P3; "LT MF P Part Y") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59926 "LT MF P Host SSN"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part A") { ApplicationArea = All; } part(P2; "LT MF P Part B") { ApplicationArea = All; } part(P3; "LT MF P Part X") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59927 "LT MF P Host NNS"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MF P Part X") { ApplicationArea = All; } part(P2; "LT MF P Part Y") { ApplicationArea = All; } part(P3; "LT MF P Part A") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 59928 "LT MF P Host RecSS"
{
    PageType = Card;
    SourceTable = "LT MF P Row";
    layout { area(Content) { part(P1; "LT MF P Part A") { ApplicationArea = All; } part(P2; "LT MF P Part B") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MF P Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

codeunit 59929 "LT MF Parts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SS";
    begin
        T.Reset('Page,A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SS";
    begin
        T.Reset('Page,A,B');
        asserterror RunSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SS";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SS";
    begin
        T.Reset('');
        asserterror RunSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SS";
    begin
        T.Reset('A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SS";
    begin
        T.Reset('Page,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SS";
    begin
        T.Reset('Page,B');
        asserterror RunSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SS";
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSS')]
    procedure SS_Part2Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SS";
    begin
        T.Reset('Page,A');
        asserterror RunSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NN";
    begin
        T.Reset('Page,X,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NN";
    begin
        T.Reset('Page,X,Y');
        asserterror RunNN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NN";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NN";
    begin
        T.Reset('');
        asserterror RunNN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NN";
    begin
        T.Reset('X,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NN";
    begin
        T.Reset('Page,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NN";
    begin
        T.Reset('Page,Y');
        asserterror RunNN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NN";
    begin
        T.Reset('Page,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNN')]
    procedure NN_Part2Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NN";
    begin
        T.Reset('Page,X');
        asserterror RunNN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SN";
    begin
        T.Reset('Page,A,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SN";
    begin
        T.Reset('Page,A,X');
        asserterror RunSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SN";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SN";
    begin
        T.Reset('');
        asserterror RunSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SN";
    begin
        T.Reset('A,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SN";
    begin
        T.Reset('Page,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SN";
    begin
        T.Reset('Page,X');
        asserterror RunSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SN";
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSN')]
    procedure SN_Part2Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SN";
    begin
        T.Reset('Page,A');
        asserterror RunSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NS";
    begin
        T.Reset('Page,X,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NS";
    begin
        T.Reset('Page,X,A');
        asserterror RunNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NS";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NS";
    begin
        T.Reset('');
        asserterror RunNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NS";
    begin
        T.Reset('X,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NS";
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NS";
    begin
        T.Reset('Page,A');
        asserterror RunNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NS";
    begin
        T.Reset('Page,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNS')]
    procedure NS_Part2Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NS";
    begin
        T.Reset('Page,X');
        asserterror RunNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('Page,A,B,C');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'C:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('Page,A,B,C');
        asserterror RunSSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'C:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('');
        asserterror RunSSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('A,B,C');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'C:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('Page,B,C');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('Page,B,C');
        asserterror RunSSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'C:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('Page,A,C');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'C:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part3Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('Page,A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part3Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('Page,A,B');
        asserterror RunSSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSS')]
    procedure SSS_Part1And3Refuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSS";
    begin
        T.Reset('Page,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'C:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('Page,X,Y,Z');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Z:None|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('Page,X,Y,Z');
        asserterror RunNNN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Z:None|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('');
        asserterror RunNNN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('X,Y,Z');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Z:None|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('Page,Y,Z');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Z:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('Page,Y,Z');
        asserterror RunNNN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Z:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('Page,X,Z');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Z:None|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part3Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('Page,X,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part3Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('Page,X,Y');
        asserterror RunNNN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNN')]
    procedure NNN_Part1And3Refuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNN";
    begin
        T.Reset('Page,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Z:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('Page,A,X,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('Page,A,X,B');
        asserterror RunSNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('');
        asserterror RunSNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('A,X,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None|X:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('Page,X,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('Page,X,B');
        asserterror RunSNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None|X:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('Page,A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part3Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('Page,A,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part3Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('Page,A,X');
        asserterror RunSNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSNS')]
    procedure SNS_Part1And3Refuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SNS";
    begin
        T.Reset('Page,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('Page,X,A,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None|A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('Page,X,A,Y');
        asserterror RunNSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None|A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('');
        asserterror RunNSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('X,A,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None|A:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('Page,A,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('Page,A,Y');
        asserterror RunNSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None|A:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('Page,X,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part3Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('Page,X,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part3Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('Page,X,A');
        asserterror RunNSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNSN')]
    procedure NSN_Part1And3Refuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NSN";
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('Page,A,B,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('Page,A,B,X');
        asserterror RunSSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('');
        asserterror RunSSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('A,B,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None|B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('Page,B,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('Page,B,X');
        asserterror RunSSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None|B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('Page,A,X');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None|B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_Part3Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('Page,A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_Part3Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('Page,A,B');
        asserterror RunSSN();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrSSN')]
    procedure SSN_Part1And3Refuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host SSN";
    begin
        T.Reset('Page,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('Page,X,Y,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('Page,X,Y,A');
        asserterror RunNNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('');
        asserterror RunNNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('X,Y,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None|Y:None|X:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('Page,Y,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('Page,Y,A');
        asserterror RunNNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None|Y:None|X:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('Page,X,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None|Y:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_Part3Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('Page,X,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_Part3Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('Page,X,Y');
        asserterror RunNNS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrNNS')]
    procedure NNS_Part1And3Refuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host NNS";
    begin
        T.Reset('Page,Y');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host RecSS";
    begin
        T.Reset('Page,A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllAllow_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host RecSS";
    begin
        T.Reset('Page,A,B');
        asserterror RunRecSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host RecSS";
    begin
        T.Reset('');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_AllRefuse_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host RecSS";
    begin
        T.Reset('');
        asserterror RunRecSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_PageRefuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host RecSS";
    begin
        T.Reset('A,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None|A:None|Page:OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host RecSS";
    begin
        T.Reset('Page,B');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part1Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host RecSS";
    begin
        T.Reset('Page,B');
        asserterror RunRecSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None|A:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_Direct()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host RecSS";
    begin
        T.Reset('Page,A');
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErrRecSS')]
    procedure RecSS_Part2Refuses_Proc()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT MF P Host RecSS";
    begin
        T.Reset('Page,A');
        asserterror RunRecSS();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'B:None');
        Observer.Verify();
    end;

    local procedure RunSS()
    var
        P: Page "LT MF P Host SS";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrSS(var Modal: TestPage "LT MF P Host SS")
    begin
        Error('Handler failure');
    end;

    local procedure RunNN()
    var
        P: Page "LT MF P Host NN";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrNN(var Modal: TestPage "LT MF P Host NN")
    begin
        Error('Handler failure');
    end;

    local procedure RunSN()
    var
        P: Page "LT MF P Host SN";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrSN(var Modal: TestPage "LT MF P Host SN")
    begin
        Error('Handler failure');
    end;

    local procedure RunNS()
    var
        P: Page "LT MF P Host NS";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrNS(var Modal: TestPage "LT MF P Host NS")
    begin
        Error('Handler failure');
    end;

    local procedure RunSSS()
    var
        P: Page "LT MF P Host SSS";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrSSS(var Modal: TestPage "LT MF P Host SSS")
    begin
        Error('Handler failure');
    end;

    local procedure RunNNN()
    var
        P: Page "LT MF P Host NNN";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrNNN(var Modal: TestPage "LT MF P Host NNN")
    begin
        Error('Handler failure');
    end;

    local procedure RunSNS()
    var
        P: Page "LT MF P Host SNS";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrSNS(var Modal: TestPage "LT MF P Host SNS")
    begin
        Error('Handler failure');
    end;

    local procedure RunNSN()
    var
        P: Page "LT MF P Host NSN";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrNSN(var Modal: TestPage "LT MF P Host NSN")
    begin
        Error('Handler failure');
    end;

    local procedure RunSSN()
    var
        P: Page "LT MF P Host SSN";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrSSN(var Modal: TestPage "LT MF P Host SSN")
    begin
        Error('Handler failure');
    end;

    local procedure RunNNS()
    var
        P: Page "LT MF P Host NNS";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrNNS(var Modal: TestPage "LT MF P Host NNS")
    begin
        Error('Handler failure');
    end;

    local procedure RunRecSS()
    var
        P: Page "LT MF P Host RecSS";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure HErrRecSS(var Modal: TestPage "LT MF P Host RecSS")
    begin
        Error('Handler failure');
    end;

    var
        T: Codeunit "LT MF P Trace";
}
