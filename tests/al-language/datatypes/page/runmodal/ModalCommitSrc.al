// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 52530-52535 (names LT MD ...)
// local object: a host page with a source table and two parts whose close triggers run Commit, and a trace of the triggers, are the subject; no shared fixture has them.
// Probe: al-runner issue 6924. A ModalPageHandler raises an error, the host page (with a source table; Card with two
//   ListParts A and B) closes, and one close trigger runs Commit. Commit locations: PageQ, PartAQ, PartBQ (OnQueryClosePage of the page,
//   of part A, of part B), PageC, PartAC, PartBC (OnClosePage of the same), None (no Commit). Write: a row PRE is inserted before the
//   RunModal without a Commit, and the trigger inserts a row CW before its Commit; NoWrite: no row is written. Forms: P.RunModal() (VarPlain), Act := Page.RunModal(Id) (StaticAct), P.LookupMode(true) with Act := P.RunModal() (VarLookupAct).
//   Configurations: every close allowed (AllAllow), only the page refuses (PageRefuses), part A refuses (PartARefuses), part B refuses
//   (PartBRefuses). After the asserterror the test reads the rows PRE and CW and the row count.
// Trace marks: H = the ModalPageHandler ran and raised, A = the page action ran and raised; they come first in every trace, so a refused
//   close that shows FormCloseNotAllowed also shows that the handler (and the action) ran before the close triggers.
// Area: Commit in OnQueryClosePage and OnClosePage of a page and of a part when a modal page closes after a handler error.
// Result: measured on 27.5, 28.5 and 29.0 (the assertions are the same on all three). A Commit in a close trigger is accepted in every
//   location, form, configuration and host. It changes neither the error (Handler failure with code Dialog when the close is allowed,
//   "The page cannot be closed at this time." with code FormCloseNotAllowed when a part or the page refuses) nor the order of the
//   triggers, nor the close action. Only the triggers that run commit: an OnClosePage trigger runs only when the close is allowed, and a
//   part that is not asked because a part declared after it refused does not commit. The Commit also commits the earlier uncommitted
//   rows of the test: with a Commit that ran, both PRE and CW are in the table after the error (count 2 with writes); without a Commit
//   that ran, asserterror rolled both back (count 0).
// Not measured: a Commit in a procedure below the asserterror; more than two parts; a Commit that raises its own error.

table 52530 "LT MD Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 52531 "LT MD Trace"
{
    SingleInstance = true;

    procedure Reset(AllowedSources: Text; CommitLocation: Text; Write: Boolean)
    begin
        Trace := '';
        Allowed := ',' + AllowedSources + ',';
        CommitAt := CommitLocation;
        WriteFirst := Write;
    end;

    procedure Add(Source: Text; CloseAction: Action)
    begin
        Mark(Source + ':' + Format(CloseAction, 0, 9));
    end;

    procedure Hit(Location: Text)
    var
        R: Record "LT MD Row";
    begin
        if CommitAt <> Location then
            exit;
        if WriteFirst then begin
            R."No." := 'CW';
            R.Insert();
        end;
        Commit();
        Mark('Committed@' + Location);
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
        CommitAt: Text;
        WriteFirst: Boolean;
}

page 52532 "LT MD Part A"
{
    PageType = ListPart;
    SourceTable = "LT MD Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MD Trace";
    begin
        T.Add('A', CloseAction);
        T.Hit('PartAQ');
        exit(T.IsCloseAllowed('A'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MD Trace";
    begin
        T.Mark('AC');
        T.Hit('PartAC');
    end;
}

page 52533 "LT MD Part B"
{
    PageType = ListPart;
    SourceTable = "LT MD Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MD Trace";
    begin
        T.Add('B', CloseAction);
        T.Hit('PartBQ');
        exit(T.IsCloseAllowed('B'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MD Trace";
    begin
        T.Mark('BC');
        T.Hit('PartBC');
    end;
}

page 52534 "LT MD HostSrc"
{
    PageType = Card;
    SourceTable = "LT MD Row";
    layout { area(Content) { part(P1; "LT MD Part A") { ApplicationArea = All; } part(P2; "LT MD Part B") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MD Trace";
    begin
        T.Add('Page', CloseAction);
        T.Hit('PageQ');
        exit(T.IsCloseAllowed('Page'));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MD Trace";
    begin
        T.Mark('PageC');
        T.Hit('PageC');
    end;
}

codeunit 52535 "LT MD HostSrc Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'None', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'None', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'None', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'None', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'None', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'None', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'None', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'None', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'None', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'None', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'None', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_NoWrite_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'None', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure None_Write_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'None', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|Committed@PageQ|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|Committed@PageQ|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|Committed@PageQ|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|Committed@PageQ');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|Committed@PageQ');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|Committed@PageQ');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_NoWrite_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|Committed@PageQ|BC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|Committed@PageQ|BC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|Committed@PageQ|BC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|Committed@PageQ');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|Committed@PageQ');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|Committed@PageQ');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageQ_Write_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:OK|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_NoWrite_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:OK|BC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:OK');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:LookupCancel');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ|Page:LookupCancel');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Committed@PartAQ');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAQ_Write_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:OK|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBQ', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBQ', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_NoWrite_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBQ', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:OK|BC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:LookupCancel|BC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:OK');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ|A:None');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBQ_Write_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBQ', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|Committed@PartBQ');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC|Committed@PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC|Committed@PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC|Committed@PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_NoWrite_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|PageC|Committed@PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC|Committed@PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|PageC|Committed@PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PageC_Write_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PageC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|Committed@PartAC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|Committed@PartAC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|Committed@PartAC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_NoWrite_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|AC|Committed@PartAC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|Committed@PartAC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|AC|Committed@PartAC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartAC_Write_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartAC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|Committed@PartBC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|Committed@PartBC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|Committed@PartBC|AC|PageC');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBC', false);
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBC', false);
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_NoWrite_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBC', false);
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_AllAllow_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK|BC|Committed@PartBC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_AllAllow_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|Committed@PartBC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_AllAllow_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A,B', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'Handler failure');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel|BC|Committed@PartBC|AC|PageC');
        Observer.Expect('pre row', 'Yes');
        Observer.Expect('commit row', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_PageRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:OK');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_PageRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_PageRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('A,B', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None|Page:LookupCancel');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_PartARefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_PartARefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_PartARefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,B', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None|A:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_PartBRefuses_VarPlain()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_PartBRefuses_VarLookupAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        P.LookupMode(true);
        asserterror Act := P.RunModal();
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HErr')]
    procedure PartBC_Write_PartBRefuses_StaticAct()
    var
        Row: Record "LT MD Row";
        Observer: Codeunit "Probe Observer";
        P: Page "LT MD HostSrc";
        Act: Action;
    begin
        Row.DeleteAll();
        Commit();
        T.Reset('Page,A', 'PartBC', true);
        Row."No." := 'PRE';
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT MD HostSrc");
        Observer.ObserveError('run');
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('pre row', Format(Row.Get('PRE')));
        Observer.Observe('commit row', Format(Row.Get('CW')));
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('trace', 'H|B:None');
        Observer.Expect('pre row', 'No');
        Observer.Expect('commit row', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HErr(var Modal: TestPage "LT MD HostSrc")
    begin
        T.Mark('H');
        Error('Handler failure');
    end;

    var
        T: Codeunit "LT MD Trace";
}
