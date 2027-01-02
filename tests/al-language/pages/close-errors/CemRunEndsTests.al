// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application#handler-methods
// Scope: in-scope
// local object: the close triggers of the pages are under test, and CEM Cfg has no switch for these endings
// Fixtures used: Assert (60021); CEM Row, CEM Line, CEM Cfg (the log) and CEM Help of CemFixtures.al
// Probe (al-runner issue 10306): the page of Page.Run closes after its PageHandler raised an error.
// Area: HOW the close ends x the page x what happens beside it; every cell is one test,
//   <page run>_<how the handler ends>_<ending>_<beside>[_<dialog handler>]:
//   - the handler raises its own error, or invokes Cancel on a page that has none;
//   - ending: OnQueryClosePage or OnClosePage raises (TestField, an empty text, an ErrorInfo, after a write), answers false, writes, commits,
//     asks a Confirm, a Message or a StrMenu; with no handler for it, or one that answers, writes or raises;
//   - beside: Nothing, the handler writes (InsertOther), a write is pending before the run (WriteBeforeRun), the run stands in a procedure
//     of another codeunit (ViaCodeunit). The other pages have Nothing and ViaCodeunit.
// Measured: the page closes once, whatever its triggers do, and OnClosePage runs only when OnQueryClosePage answered true. The caller gets an
//   error, never a return. GetLastErrorText gives the handler's error when the run stands in a procedure. In the asserterror itself it gives
//   the error the close raised last: FormCloseNotAllowed for a refusal, the unhandled Message that would have shown the error, the closing
//   error of OnClosePage. What a trigger committed stays.
// Not written: a MessageHandler beside a refused close. BC never calls it there, and a handler that is not called fails the test.
// The endings that raise a plain Error or ask a Confirm in OnClosePage without a handler are in CemRunBesideTests.al.
// BC versions: 28.5 (local W1 container).
codeunit 88316 "CEM Run Ends Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Ends: Codeunit "CEM Ends";

    local procedure Initialize()
    begin
        Help.Setup('none', '', 0);
        Ends.Set('', false, false);
    end;

    local procedure Start(var Row: Record "CEM Row"; Source: Text; Cancels: Boolean; Beside: Integer)
    begin
        Ends.Set(Source, Cancels, Beside = 1);
        if Beside = 2 then
            Ends.AddLine(9);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
    end;

    // The error code | the error text | the triggers and handlers | the rows after the error took back what was not committed.
    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(
            Expected, '| ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Help.Names(),
            'the last error, the triggers and the rows');
    end;

    local procedure RunCard(Source: Text; Cancels: Boolean; Beside: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
    begin
        Start(Row, Source, Cancels, Beside);
        asserterror begin
            if Beside = 3 then
                Ends.RunCard(Row)
            else begin
                Page.Run(Page::"CEM Ends Card", Row);
            end;
            Cfg.Add('returned');
            Error('returned');
        end;
        Check(Expected);
    end;

    local procedure RunCardVar(Source: Text; Cancels: Boolean; Beside: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Ends Card";
    begin
        Start(Row, Source, Cancels, Beside);
        asserterror begin
            if Beside = 3 then
                Ends.RunCardVar(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Cfg.Add('returned');
            Error('returned');
        end;
        Check(Expected);
    end;

    local procedure RunList(Source: Text; Cancels: Boolean; Beside: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
    begin
        Start(Row, Source, Cancels, Beside);
        asserterror begin
            if Beside = 3 then
                Ends.RunList(Row)
            else begin
                Page.Run(Page::"CEM Ends List", Row);
            end;
            Cfg.Add('returned');
            Error('returned');
        end;
        Check(Expected);
    end;

    local procedure RunWizard(Source: Text; Cancels: Boolean; Beside: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Ends Wizard";
    begin
        Start(Row, Source, Cancels, Beside);
        asserterror begin
            if Beside = 3 then
                Ends.RunWizard(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Cfg.Add('returned');
            Error('returned');
        end;
        Check(Expected);
    end;

    [PageHandler]
    procedure CardEnds(var P: TestPage "CEM Ends Card")
    begin
        if Ends.Writes() then
            Ends.AddLine(9);
        if Ends.Cancels() then
            P.Cancel().Invoke();
        Error('CEM handler error');
    end;

    [PageHandler]
    procedure ListEnds(var P: TestPage "CEM Ends List")
    begin
        if Ends.Writes() then
            Ends.AddLine(9);
        if Ends.Cancels() then
            P.Cancel().Invoke();
        Error('CEM handler error');
    end;

    [PageHandler]
    procedure WizardEnds(var P: TestPage "CEM Ends Wizard")
    begin
        if Ends.Writes() then
            Ends.AddLine(9);
        if Ends.Cancels() then
            P.Cancel().Invoke();
        Error('CEM handler error');
    end;

    [ConfirmHandler]
    procedure ConfirmAnswered(Question: Text; var Reply: Boolean)
    begin
        Cfg.Add('H-confirm ' + Question);
        Reply := true;
    end;

    [ConfirmHandler]
    procedure ConfirmWrites(Question: Text; var Reply: Boolean)
    begin
        Cfg.Add('H-confirm ' + Question);
        Ends.AddLine(7);
        Reply := true;
    end;

    [ConfirmHandler]
    procedure ConfirmRaises(Question: Text; var Reply: Boolean)
    begin
        Cfg.Add('H-confirm ' + Question);
        Error('CEM confirm handler error');
    end;

    [MessageHandler]
    procedure MessageTaken(Text: Text)
    begin
        Cfg.Add('H-message ' + Text);
    end;

    [MessageHandler]
    procedure MessageWrites(Text: Text)
    begin
        Cfg.Add('H-message ' + Text);
        Ends.AddLine(7);
    end;

    [MessageHandler]
    procedure MessageRaises(Text: Text)
    begin
        Cfg.Add('H-message ' + Text);
        Error('CEM message handler error');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryFalse_Nothing()
    begin
        Initialize();

        RunCard('q-veto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryFalse_InsertOther()
    begin
        Initialize();

        RunCard('q-veto', false, 1, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryFalse_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-veto', false, 2, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryFalse_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-veto', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryTestField_Nothing()
    begin
        Initialize();

        RunCard('q-testfield', false, 0, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryTestField_InsertOther()
    begin
        Initialize();

        RunCard('q-testfield', false, 1, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryTestField_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-testfield', false, 2, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-testfield', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryEmptyError_Nothing()
    begin
        Initialize();

        RunCard('q-empty', false, 0, '| Dialog |  | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryEmptyError_InsertOther()
    begin
        Initialize();

        RunCard('q-empty', false, 1, '| Dialog |  | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryEmptyError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-empty', false, 2, '| Dialog |  | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-empty', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryWrites_Nothing()
    begin
        Initialize();

        RunCard('q-write', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryWrites_InsertOther()
    begin
        Initialize();

        RunCard('q-write', false, 1, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryWrites_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-write', false, 2, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryWrites_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-write', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryWritesThenError_Nothing()
    begin
        Initialize();

        RunCard('q-writeerr', false, 0, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryWritesThenError_InsertOther()
    begin
        Initialize();

        RunCard('q-writeerr', false, 1, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryWritesThenError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-writeerr', false, 2, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-writeerr', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryCommits_Nothing()
    begin
        Initialize();

        RunCard('q-commit', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryCommits_InsertOther()
    begin
        Initialize();

        RunCard('q-commit', false, 1, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryCommits_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-commit', false, 2, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryCommits_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-commit', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryConfirm_Nothing()
    begin
        Initialize();

        RunCard('q-confirm', false, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryConfirm_InsertOther()
    begin
        Initialize();

        RunCard('q-confirm', false, 1, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-confirm', false, 2, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-confirm', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryConfirmFalse_Nothing()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryConfirmFalse_InsertOther()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 1, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryConfirmFalse_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 2, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryConfirmFalse_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryMessage_Nothing()
    begin
        Initialize();

        RunCard('q-message', false, 0, '| TestWrapped | Unhandled UI: Message CEM query message | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryMessage_InsertOther()
    begin
        Initialize();

        RunCard('q-message', false, 1, '| TestWrapped | Unhandled UI: Message CEM query message | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryMessage_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-message', false, 2, '| TestWrapped | Unhandled UI: Message CEM query message | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_QueryMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-message', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseTestField_Nothing()
    begin
        Initialize();

        RunCard('c-testfield', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseTestField_InsertOther()
    begin
        Initialize();

        RunCard('c-testfield', false, 1, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseTestField_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-testfield', false, 2, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-testfield', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseEmptyError_Nothing()
    begin
        Initialize();

        RunCard('c-empty', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseEmptyError_InsertOther()
    begin
        Initialize();

        RunCard('c-empty', false, 1, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseEmptyError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-empty', false, 2, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-empty', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseWrites_Nothing()
    begin
        Initialize();

        RunCard('c-write', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseWrites_InsertOther()
    begin
        Initialize();

        RunCard('c-write', false, 1, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseWrites_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-write', false, 2, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseWrites_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-write', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseWritesThenError_Nothing()
    begin
        Initialize();

        RunCard('c-writeerr', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseWritesThenError_InsertOther()
    begin
        Initialize();

        RunCard('c-writeerr', false, 1, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseWritesThenError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-writeerr', false, 2, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-writeerr', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseCommits_Nothing()
    begin
        Initialize();

        RunCard('c-commit', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseCommits_InsertOther()
    begin
        Initialize();

        RunCard('c-commit', false, 1, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseCommits_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-commit', false, 2, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseCommits_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-commit', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseMessage_Nothing()
    begin
        Initialize();

        RunCard('c-message', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseMessage_InsertOther()
    begin
        Initialize();

        RunCard('c-message', false, 1, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseMessage_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-message', false, 2, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-message', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseStrMenu_Nothing()
    begin
        Initialize();

        RunCard('c-strmenu', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseStrMenu_InsertOther()
    begin
        Initialize();

        RunCard('c-strmenu', false, 1, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseStrMenu_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-strmenu', false, 2, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseStrMenu_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-strmenu', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseErrorInfo_Nothing()
    begin
        Initialize();

        RunCard('c-errorinfo', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseErrorInfo_InsertOther()
    begin
        Initialize();

        RunCard('c-errorinfo', false, 1, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseErrorInfo_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-errorinfo', false, 2, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Error_CloseErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-errorinfo', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryFalse_Nothing()
    begin
        Initialize();

        RunCard('q-veto', true, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryFalse_InsertOther()
    begin
        Initialize();

        RunCard('q-veto', true, 1, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryFalse_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-veto', true, 2, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryFalse_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-veto', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryTestField_Nothing()
    begin
        Initialize();

        RunCard('q-testfield', true, 0, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryTestField_InsertOther()
    begin
        Initialize();

        RunCard('q-testfield', true, 1, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryTestField_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-testfield', true, 2, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-testfield', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryEmptyError_Nothing()
    begin
        Initialize();

        RunCard('q-empty', true, 0, '| Dialog |  | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryEmptyError_InsertOther()
    begin
        Initialize();

        RunCard('q-empty', true, 1, '| Dialog |  | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryEmptyError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-empty', true, 2, '| Dialog |  | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-empty', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryWrites_Nothing()
    begin
        Initialize();

        RunCard('q-write', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryWrites_InsertOther()
    begin
        Initialize();

        RunCard('q-write', true, 1, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryWrites_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-write', true, 2, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryWrites_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-write', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryWritesThenError_Nothing()
    begin
        Initialize();

        RunCard('q-writeerr', true, 0, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryWritesThenError_InsertOther()
    begin
        Initialize();

        RunCard('q-writeerr', true, 1, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryWritesThenError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-writeerr', true, 2, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-writeerr', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryCommits_Nothing()
    begin
        Initialize();

        RunCard('q-commit', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryCommits_InsertOther()
    begin
        Initialize();

        RunCard('q-commit', true, 1, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryCommits_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-commit', true, 2, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryCommits_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-commit', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryConfirm_Nothing()
    begin
        Initialize();

        RunCard('q-confirm', true, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryConfirm_InsertOther()
    begin
        Initialize();

        RunCard('q-confirm', true, 1, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-confirm', true, 2, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-confirm', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryConfirmFalse_Nothing()
    begin
        Initialize();

        RunCard('q-confirmveto', true, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryConfirmFalse_InsertOther()
    begin
        Initialize();

        RunCard('q-confirmveto', true, 1, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryConfirmFalse_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-confirmveto', true, 2, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryConfirmFalse_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-confirmveto', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryMessage_Nothing()
    begin
        Initialize();

        RunCard('q-message', true, 0, '| TestWrapped | Unhandled UI: Message CEM query message | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryMessage_InsertOther()
    begin
        Initialize();

        RunCard('q-message', true, 1, '| TestWrapped | Unhandled UI: Message CEM query message | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryMessage_WriteBeforeRun()
    begin
        Initialize();

        RunCard('q-message', true, 2, '| TestWrapped | Unhandled UI: Message CEM query message | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_QueryMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-message', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseTestField_Nothing()
    begin
        Initialize();

        RunCard('c-testfield', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseTestField_InsertOther()
    begin
        Initialize();

        RunCard('c-testfield', true, 1, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseTestField_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-testfield', true, 2, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-testfield', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseEmptyError_Nothing()
    begin
        Initialize();

        RunCard('c-empty', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseEmptyError_InsertOther()
    begin
        Initialize();

        RunCard('c-empty', true, 1, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseEmptyError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-empty', true, 2, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-empty', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseWrites_Nothing()
    begin
        Initialize();

        RunCard('c-write', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseWrites_InsertOther()
    begin
        Initialize();

        RunCard('c-write', true, 1, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseWrites_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-write', true, 2, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseWrites_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-write', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseWritesThenError_Nothing()
    begin
        Initialize();

        RunCard('c-writeerr', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseWritesThenError_InsertOther()
    begin
        Initialize();

        RunCard('c-writeerr', true, 1, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseWritesThenError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-writeerr', true, 2, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-writeerr', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseCommits_Nothing()
    begin
        Initialize();

        RunCard('c-commit', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseCommits_InsertOther()
    begin
        Initialize();

        RunCard('c-commit', true, 1, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseCommits_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-commit', true, 2, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseCommits_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-commit', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseMessage_Nothing()
    begin
        Initialize();

        RunCard('c-message', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseMessage_InsertOther()
    begin
        Initialize();

        RunCard('c-message', true, 1, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseMessage_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-message', true, 2, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-message', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseStrMenu_Nothing()
    begin
        Initialize();

        RunCard('c-strmenu', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseStrMenu_InsertOther()
    begin
        Initialize();

        RunCard('c-strmenu', true, 1, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseStrMenu_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-strmenu', true, 2, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseStrMenu_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-strmenu', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseErrorInfo_Nothing()
    begin
        Initialize();

        RunCard('c-errorinfo', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseErrorInfo_InsertOther()
    begin
        Initialize();

        RunCard('c-errorinfo', true, 1, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseErrorInfo_WriteBeforeRun()
    begin
        Initialize();

        RunCard('c-errorinfo', true, 2, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardRun_Cancel_CloseErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-errorinfo', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmAnswered')]
    procedure CardRun_Error_CloseConfirm_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunCard('c-confirm', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmAnswered')]
    procedure CardRun_Error_CloseConfirm_ViaCodeunit_ConfirmAnswered()
    begin
        Initialize();

        RunCard('c-confirm', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmAnswered')]
    procedure CardRun_Error_QueryConfirm_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunCard('q-confirm', false, 0, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; Q-yes; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmAnswered')]
    procedure CardRun_Error_QueryConfirm_ViaCodeunit_ConfirmAnswered()
    begin
        Initialize();

        RunCard('q-confirm', false, 3, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; Q-yes; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmAnswered')]
    procedure CardRun_Error_QueryConfirmFalse_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmAnswered')]
    procedure CardRun_Error_QueryConfirmFalse_ViaCodeunit_ConfirmAnswered()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 3, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmWrites')]
    procedure CardRun_Error_CloseConfirm_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunCard('c-confirm', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmWrites')]
    procedure CardRun_Error_CloseConfirm_ViaCodeunit_ConfirmWrites()
    begin
        Initialize();

        RunCard('c-confirm', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmWrites')]
    procedure CardRun_Error_QueryConfirm_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunCard('q-confirm', false, 0, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; Q-yes; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmWrites')]
    procedure CardRun_Error_QueryConfirm_ViaCodeunit_ConfirmWrites()
    begin
        Initialize();

        RunCard('q-confirm', false, 3, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; Q-yes; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmWrites')]
    procedure CardRun_Error_QueryConfirmFalse_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmWrites')]
    procedure CardRun_Error_QueryConfirmFalse_ViaCodeunit_ConfirmWrites()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 3, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmRaises')]
    procedure CardRun_Error_CloseConfirm_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunCard('c-confirm', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM confirm handler error | Q-card OK; C-card; H-confirm CEM close confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmRaises')]
    procedure CardRun_Error_CloseConfirm_ViaCodeunit_ConfirmRaises()
    begin
        Initialize();

        RunCard('c-confirm', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; H-confirm CEM close confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmRaises')]
    procedure CardRun_Error_QueryConfirm_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunCard('q-confirm', false, 0, '| TestWrapped:Dialog | CEM confirm handler error | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmRaises')]
    procedure CardRun_Error_QueryConfirm_ViaCodeunit_ConfirmRaises()
    begin
        Initialize();

        RunCard('q-confirm', false, 3, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmRaises')]
    procedure CardRun_Error_QueryConfirmFalse_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 0, '| TestWrapped:Dialog | CEM confirm handler error | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmRaises')]
    procedure CardRun_Error_QueryConfirmFalse_ViaCodeunit_ConfirmRaises()
    begin
        Initialize();

        RunCard('q-confirmveto', false, 3, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageTaken')]
    procedure CardRun_Error_QueryError_Nothing_MessageTaken()
    begin
        Initialize();

        RunCard('q-error', false, 0, '| Dialog | CEM query close error | Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageTaken')]
    procedure CardRun_Error_QueryError_ViaCodeunit_MessageTaken()
    begin
        Initialize();

        RunCard('q-error', false, 3, '| Dialog | CEM handler error | Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageTaken')]
    procedure CardRun_Error_CloseMessage_Nothing_MessageTaken()
    begin
        Initialize();

        RunCard('c-message', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageTaken')]
    procedure CardRun_Error_CloseMessage_ViaCodeunit_MessageTaken()
    begin
        Initialize();

        RunCard('c-message', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageTaken')]
    procedure CardRun_Error_QueryMessage_Nothing_MessageTaken()
    begin
        Initialize();

        RunCard('q-message', false, 0, '| Dialog | CEM handler error | Q-card OK; H-message CEM query message; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageTaken')]
    procedure CardRun_Error_QueryMessage_ViaCodeunit_MessageTaken()
    begin
        Initialize();

        RunCard('q-message', false, 3, '| Dialog | CEM handler error | Q-card OK; H-message CEM query message; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageWrites')]
    procedure CardRun_Error_QueryError_Nothing_MessageWrites()
    begin
        Initialize();

        RunCard('q-error', false, 0, '| Dialog | CEM query close error | Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageWrites')]
    procedure CardRun_Error_QueryError_ViaCodeunit_MessageWrites()
    begin
        Initialize();

        RunCard('q-error', false, 3, '| Dialog | CEM handler error | Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageWrites')]
    procedure CardRun_Error_CloseMessage_Nothing_MessageWrites()
    begin
        Initialize();

        RunCard('c-message', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageWrites')]
    procedure CardRun_Error_CloseMessage_ViaCodeunit_MessageWrites()
    begin
        Initialize();

        RunCard('c-message', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageWrites')]
    procedure CardRun_Error_QueryMessage_Nothing_MessageWrites()
    begin
        Initialize();

        RunCard('q-message', false, 0, '| Dialog | CEM handler error | Q-card OK; H-message CEM query message; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageWrites')]
    procedure CardRun_Error_QueryMessage_ViaCodeunit_MessageWrites()
    begin
        Initialize();

        RunCard('q-message', false, 3, '| Dialog | CEM handler error | Q-card OK; H-message CEM query message; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageRaises')]
    procedure CardRun_Error_QueryError_Nothing_MessageRaises()
    begin
        Initialize();

        RunCard('q-error', false, 0, '| TestWrapped:Dialog | CEM message handler error | Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageRaises')]
    procedure CardRun_Error_QueryError_ViaCodeunit_MessageRaises()
    begin
        Initialize();

        RunCard('q-error', false, 3, '| Dialog | CEM handler error | Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageRaises')]
    procedure CardRun_Error_CloseMessage_Nothing_MessageRaises()
    begin
        Initialize();

        RunCard('c-message', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM message handler error | Q-card OK; C-card; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageRaises')]
    procedure CardRun_Error_CloseMessage_ViaCodeunit_MessageRaises()
    begin
        Initialize();

        RunCard('c-message', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageRaises')]
    procedure CardRun_Error_QueryMessage_Nothing_MessageRaises()
    begin
        Initialize();

        RunCard('q-message', false, 0, '| TestWrapped:Dialog | CEM message handler error | Q-card OK; H-message CEM query message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageRaises')]
    procedure CardRun_Error_QueryMessage_ViaCodeunit_MessageRaises()
    begin
        Initialize();

        RunCard('q-message', false, 3, '| Dialog | CEM handler error | Q-card OK; H-message CEM query message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryFalse_Nothing()
    begin
        Initialize();

        RunCardVar('q-veto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryFalse_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-veto', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryTestField_Nothing()
    begin
        Initialize();

        RunCardVar('q-testfield', false, 0, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryTestField_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-testfield', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryEmptyError_Nothing()
    begin
        Initialize();

        RunCardVar('q-empty', false, 0, '| Dialog |  | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-empty', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryWrites_Nothing()
    begin
        Initialize();

        RunCardVar('q-write', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryWrites_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-write', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryWritesThenError_Nothing()
    begin
        Initialize();

        RunCardVar('q-writeerr', false, 0, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-writeerr', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryCommits_Nothing()
    begin
        Initialize();

        RunCardVar('q-commit', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryCommits_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-commit', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryConfirm_Nothing()
    begin
        Initialize();

        RunCardVar('q-confirm', false, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-confirm', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryConfirmFalse_Nothing()
    begin
        Initialize();

        RunCardVar('q-confirmveto', false, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryConfirmFalse_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-confirmveto', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryMessage_Nothing()
    begin
        Initialize();

        RunCardVar('q-message', false, 0, '| TestWrapped | Unhandled UI: Message CEM query message | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_QueryMessage_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-message', false, 3, '| Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseTestField_Nothing()
    begin
        Initialize();

        RunCardVar('c-testfield', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseTestField_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-testfield', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseEmptyError_Nothing()
    begin
        Initialize();

        RunCardVar('c-empty', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-empty', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseWrites_Nothing()
    begin
        Initialize();

        RunCardVar('c-write', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseWrites_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-write', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseWritesThenError_Nothing()
    begin
        Initialize();

        RunCardVar('c-writeerr', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-writeerr', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseCommits_Nothing()
    begin
        Initialize();

        RunCardVar('c-commit', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseCommits_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-commit', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseMessage_Nothing()
    begin
        Initialize();

        RunCardVar('c-message', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseMessage_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-message', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseStrMenu_Nothing()
    begin
        Initialize();

        RunCardVar('c-strmenu', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseStrMenu_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-strmenu', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseErrorInfo_Nothing()
    begin
        Initialize();

        RunCardVar('c-errorinfo', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Error_CloseErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-errorinfo', false, 3, '| Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryFalse_Nothing()
    begin
        Initialize();

        RunCardVar('q-veto', true, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryFalse_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-veto', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryTestField_Nothing()
    begin
        Initialize();

        RunCardVar('q-testfield', true, 0, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryTestField_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-testfield', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryEmptyError_Nothing()
    begin
        Initialize();

        RunCardVar('q-empty', true, 0, '| Dialog |  | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-empty', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryWrites_Nothing()
    begin
        Initialize();

        RunCardVar('q-write', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryWrites_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-write', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryWritesThenError_Nothing()
    begin
        Initialize();

        RunCardVar('q-writeerr', true, 0, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-writeerr', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryCommits_Nothing()
    begin
        Initialize();

        RunCardVar('q-commit', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryCommits_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-commit', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryConfirm_Nothing()
    begin
        Initialize();

        RunCardVar('q-confirm', true, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-confirm', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryConfirmFalse_Nothing()
    begin
        Initialize();

        RunCardVar('q-confirmveto', true, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryConfirmFalse_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-confirmveto', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryMessage_Nothing()
    begin
        Initialize();

        RunCardVar('q-message', true, 0, '| TestWrapped | Unhandled UI: Message CEM query message | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_QueryMessage_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('q-message', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseTestField_Nothing()
    begin
        Initialize();

        RunCardVar('c-testfield', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseTestField_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-testfield', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseEmptyError_Nothing()
    begin
        Initialize();

        RunCardVar('c-empty', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-empty', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseWrites_Nothing()
    begin
        Initialize();

        RunCardVar('c-write', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseWrites_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-write', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseWritesThenError_Nothing()
    begin
        Initialize();

        RunCardVar('c-writeerr', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-writeerr', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseCommits_Nothing()
    begin
        Initialize();

        RunCardVar('c-commit', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseCommits_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-commit', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseMessage_Nothing()
    begin
        Initialize();

        RunCardVar('c-message', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseMessage_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-message', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseStrMenu_Nothing()
    begin
        Initialize();

        RunCardVar('c-strmenu', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseStrMenu_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-strmenu', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseErrorInfo_Nothing()
    begin
        Initialize();

        RunCardVar('c-errorinfo', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds')]
    procedure CardVarRun_Cancel_CloseErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('c-errorinfo', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmAnswered')]
    procedure CardVarRun_Error_CloseConfirm_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunCardVar('c-confirm', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmAnswered')]
    procedure CardVarRun_Error_QueryConfirm_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunCardVar('q-confirm', false, 0, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; Q-yes; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmAnswered')]
    procedure CardVarRun_Error_QueryConfirmFalse_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunCardVar('q-confirmveto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmWrites')]
    procedure CardVarRun_Error_CloseConfirm_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunCardVar('c-confirm', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmWrites')]
    procedure CardVarRun_Error_QueryConfirm_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunCardVar('q-confirm', false, 0, '| Dialog | CEM handler error | Q-card OK; H-confirm CEM query confirm?; Q-yes; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmWrites')]
    procedure CardVarRun_Error_QueryConfirmFalse_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunCardVar('q-confirmveto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmRaises')]
    procedure CardVarRun_Error_CloseConfirm_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunCardVar('c-confirm', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM confirm handler error | Q-card OK; C-card; H-confirm CEM close confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmRaises')]
    procedure CardVarRun_Error_QueryConfirm_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunCardVar('q-confirm', false, 0, '| TestWrapped:Dialog | CEM confirm handler error | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,ConfirmRaises')]
    procedure CardVarRun_Error_QueryConfirmFalse_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunCardVar('q-confirmveto', false, 0, '| TestWrapped:Dialog | CEM confirm handler error | Q-card OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageTaken')]
    procedure CardVarRun_Error_QueryError_Nothing_MessageTaken()
    begin
        Initialize();

        RunCardVar('q-error', false, 0, '| Dialog | CEM query close error | Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageTaken')]
    procedure CardVarRun_Error_CloseMessage_Nothing_MessageTaken()
    begin
        Initialize();

        RunCardVar('c-message', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageTaken')]
    procedure CardVarRun_Error_QueryMessage_Nothing_MessageTaken()
    begin
        Initialize();

        RunCardVar('q-message', false, 0, '| Dialog | CEM handler error | Q-card OK; H-message CEM query message; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageWrites')]
    procedure CardVarRun_Error_QueryError_Nothing_MessageWrites()
    begin
        Initialize();

        RunCardVar('q-error', false, 0, '| Dialog | CEM query close error | Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageWrites')]
    procedure CardVarRun_Error_CloseMessage_Nothing_MessageWrites()
    begin
        Initialize();

        RunCardVar('c-message', false, 0, '| Dialog | CEM handler error | Q-card OK; C-card; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageWrites')]
    procedure CardVarRun_Error_QueryMessage_Nothing_MessageWrites()
    begin
        Initialize();

        RunCardVar('q-message', false, 0, '| Dialog | CEM handler error | Q-card OK; H-message CEM query message; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageRaises')]
    procedure CardVarRun_Error_QueryError_Nothing_MessageRaises()
    begin
        Initialize();

        RunCardVar('q-error', false, 0, '| TestWrapped:Dialog | CEM message handler error | Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageRaises')]
    procedure CardVarRun_Error_CloseMessage_Nothing_MessageRaises()
    begin
        Initialize();

        RunCardVar('c-message', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM message handler error | Q-card OK; C-card; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardEnds,MessageRaises')]
    procedure CardVarRun_Error_QueryMessage_Nothing_MessageRaises()
    begin
        Initialize();

        RunCardVar('q-message', false, 0, '| TestWrapped:Dialog | CEM message handler error | Q-card OK; H-message CEM query message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryFalse_Nothing()
    begin
        Initialize();

        RunList('q-veto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryFalse_ViaCodeunit()
    begin
        Initialize();

        RunList('q-veto', false, 3, '| Dialog | CEM handler error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryTestField_Nothing()
    begin
        Initialize();

        RunList('q-testfield', false, 0, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryTestField_ViaCodeunit()
    begin
        Initialize();

        RunList('q-testfield', false, 3, '| Dialog | CEM handler error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryEmptyError_Nothing()
    begin
        Initialize();

        RunList('q-empty', false, 0, '| Dialog |  | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunList('q-empty', false, 3, '| Dialog | CEM handler error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryWrites_Nothing()
    begin
        Initialize();

        RunList('q-write', false, 0, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryWrites_ViaCodeunit()
    begin
        Initialize();

        RunList('q-write', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryWritesThenError_Nothing()
    begin
        Initialize();

        RunList('q-writeerr', false, 0, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunList('q-writeerr', false, 3, '| Dialog | CEM handler error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryCommits_Nothing()
    begin
        Initialize();

        RunList('q-commit', false, 0, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryCommits_ViaCodeunit()
    begin
        Initialize();

        RunList('q-commit', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryConfirm_Nothing()
    begin
        Initialize();

        RunList('q-confirm', false, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryConfirm_ViaCodeunit()
    begin
        Initialize();

        RunList('q-confirm', false, 3, '| Dialog | CEM handler error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryConfirmFalse_Nothing()
    begin
        Initialize();

        RunList('q-confirmveto', false, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryConfirmFalse_ViaCodeunit()
    begin
        Initialize();

        RunList('q-confirmveto', false, 3, '| Dialog | CEM handler error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryMessage_Nothing()
    begin
        Initialize();

        RunList('q-message', false, 0, '| TestWrapped | Unhandled UI: Message CEM query message | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_QueryMessage_ViaCodeunit()
    begin
        Initialize();

        RunList('q-message', false, 3, '| Dialog | CEM handler error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseTestField_Nothing()
    begin
        Initialize();

        RunList('c-testfield', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseTestField_ViaCodeunit()
    begin
        Initialize();

        RunList('c-testfield', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseEmptyError_Nothing()
    begin
        Initialize();

        RunList('c-empty', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunList('c-empty', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseWrites_Nothing()
    begin
        Initialize();

        RunList('c-write', false, 0, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseWrites_ViaCodeunit()
    begin
        Initialize();

        RunList('c-write', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseWritesThenError_Nothing()
    begin
        Initialize();

        RunList('c-writeerr', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunList('c-writeerr', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseCommits_Nothing()
    begin
        Initialize();

        RunList('c-commit', false, 0, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseCommits_ViaCodeunit()
    begin
        Initialize();

        RunList('c-commit', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseMessage_Nothing()
    begin
        Initialize();

        RunList('c-message', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseMessage_ViaCodeunit()
    begin
        Initialize();

        RunList('c-message', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseStrMenu_Nothing()
    begin
        Initialize();

        RunList('c-strmenu', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseStrMenu_ViaCodeunit()
    begin
        Initialize();

        RunList('c-strmenu', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseErrorInfo_Nothing()
    begin
        Initialize();

        RunList('c-errorinfo', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Error_CloseErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunList('c-errorinfo', false, 3, '| Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryFalse_Nothing()
    begin
        Initialize();

        RunList('q-veto', true, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryFalse_ViaCodeunit()
    begin
        Initialize();

        RunList('q-veto', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryTestField_Nothing()
    begin
        Initialize();

        RunList('q-testfield', true, 0, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryTestField_ViaCodeunit()
    begin
        Initialize();

        RunList('q-testfield', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryEmptyError_Nothing()
    begin
        Initialize();

        RunList('q-empty', true, 0, '| Dialog |  | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunList('q-empty', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryWrites_Nothing()
    begin
        Initialize();

        RunList('q-write', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryWrites_ViaCodeunit()
    begin
        Initialize();

        RunList('q-write', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryWritesThenError_Nothing()
    begin
        Initialize();

        RunList('q-writeerr', true, 0, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunList('q-writeerr', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryCommits_Nothing()
    begin
        Initialize();

        RunList('q-commit', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryCommits_ViaCodeunit()
    begin
        Initialize();

        RunList('q-commit', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryConfirm_Nothing()
    begin
        Initialize();

        RunList('q-confirm', true, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryConfirm_ViaCodeunit()
    begin
        Initialize();

        RunList('q-confirm', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryConfirmFalse_Nothing()
    begin
        Initialize();

        RunList('q-confirmveto', true, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryConfirmFalse_ViaCodeunit()
    begin
        Initialize();

        RunList('q-confirmveto', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryMessage_Nothing()
    begin
        Initialize();

        RunList('q-message', true, 0, '| TestWrapped | Unhandled UI: Message CEM query message | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_QueryMessage_ViaCodeunit()
    begin
        Initialize();

        RunList('q-message', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseTestField_Nothing()
    begin
        Initialize();

        RunList('c-testfield', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseTestField_ViaCodeunit()
    begin
        Initialize();

        RunList('c-testfield', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseEmptyError_Nothing()
    begin
        Initialize();

        RunList('c-empty', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunList('c-empty', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseWrites_Nothing()
    begin
        Initialize();

        RunList('c-write', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseWrites_ViaCodeunit()
    begin
        Initialize();

        RunList('c-write', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseWritesThenError_Nothing()
    begin
        Initialize();

        RunList('c-writeerr', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunList('c-writeerr', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseCommits_Nothing()
    begin
        Initialize();

        RunList('c-commit', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseCommits_ViaCodeunit()
    begin
        Initialize();

        RunList('c-commit', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseMessage_Nothing()
    begin
        Initialize();

        RunList('c-message', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseMessage_ViaCodeunit()
    begin
        Initialize();

        RunList('c-message', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseStrMenu_Nothing()
    begin
        Initialize();

        RunList('c-strmenu', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseStrMenu_ViaCodeunit()
    begin
        Initialize();

        RunList('c-strmenu', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseErrorInfo_Nothing()
    begin
        Initialize();

        RunList('c-errorinfo', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds')]
    procedure ListRun_Cancel_CloseErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunList('c-errorinfo', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,ConfirmAnswered')]
    procedure ListRun_Error_CloseConfirm_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunList('c-confirm', false, 0, '| Dialog | CEM handler error | Q-list OK; C-list; H-confirm CEM close confirm?; C-list confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,ConfirmAnswered')]
    procedure ListRun_Error_QueryConfirm_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunList('q-confirm', false, 0, '| Dialog | CEM handler error | Q-list OK; H-confirm CEM query confirm?; Q-yes; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,ConfirmAnswered')]
    procedure ListRun_Error_QueryConfirmFalse_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunList('q-confirmveto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-list OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,ConfirmWrites')]
    procedure ListRun_Error_CloseConfirm_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunList('c-confirm', false, 0, '| Dialog | CEM handler error | Q-list OK; C-list; H-confirm CEM close confirm?; C-list confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,ConfirmWrites')]
    procedure ListRun_Error_QueryConfirm_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunList('q-confirm', false, 0, '| Dialog | CEM handler error | Q-list OK; H-confirm CEM query confirm?; Q-yes; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,ConfirmWrites')]
    procedure ListRun_Error_QueryConfirmFalse_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunList('q-confirmveto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-list OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,ConfirmRaises')]
    procedure ListRun_Error_CloseConfirm_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunList('c-confirm', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM confirm handler error | Q-list OK; C-list; H-confirm CEM close confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,ConfirmRaises')]
    procedure ListRun_Error_QueryConfirm_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunList('q-confirm', false, 0, '| TestWrapped:Dialog | CEM confirm handler error | Q-list OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,ConfirmRaises')]
    procedure ListRun_Error_QueryConfirmFalse_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunList('q-confirmveto', false, 0, '| TestWrapped:Dialog | CEM confirm handler error | Q-list OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,MessageTaken')]
    procedure ListRun_Error_QueryError_Nothing_MessageTaken()
    begin
        Initialize();

        RunList('q-error', false, 0, '| Dialog | CEM query close error | Q-list OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,MessageTaken')]
    procedure ListRun_Error_CloseMessage_Nothing_MessageTaken()
    begin
        Initialize();

        RunList('c-message', false, 0, '| Dialog | CEM handler error | Q-list OK; C-list; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,MessageTaken')]
    procedure ListRun_Error_QueryMessage_Nothing_MessageTaken()
    begin
        Initialize();

        RunList('q-message', false, 0, '| Dialog | CEM handler error | Q-list OK; H-message CEM query message; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,MessageWrites')]
    procedure ListRun_Error_QueryError_Nothing_MessageWrites()
    begin
        Initialize();

        RunList('q-error', false, 0, '| Dialog | CEM query close error | Q-list OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,MessageWrites')]
    procedure ListRun_Error_CloseMessage_Nothing_MessageWrites()
    begin
        Initialize();

        RunList('c-message', false, 0, '| Dialog | CEM handler error | Q-list OK; C-list; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,MessageWrites')]
    procedure ListRun_Error_QueryMessage_Nothing_MessageWrites()
    begin
        Initialize();

        RunList('q-message', false, 0, '| Dialog | CEM handler error | Q-list OK; H-message CEM query message; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,MessageRaises')]
    procedure ListRun_Error_QueryError_Nothing_MessageRaises()
    begin
        Initialize();

        RunList('q-error', false, 0, '| TestWrapped:Dialog | CEM message handler error | Q-list OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,MessageRaises')]
    procedure ListRun_Error_CloseMessage_Nothing_MessageRaises()
    begin
        Initialize();

        RunList('c-message', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM message handler error | Q-list OK; C-list; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListEnds,MessageRaises')]
    procedure ListRun_Error_QueryMessage_Nothing_MessageRaises()
    begin
        Initialize();

        RunList('q-message', false, 0, '| TestWrapped:Dialog | CEM message handler error | Q-list OK; H-message CEM query message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryFalse_Nothing()
    begin
        Initialize();

        RunWizard('q-veto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryFalse_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-veto', false, 3, '| Dialog | CEM handler error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryTestField_Nothing()
    begin
        Initialize();

        RunWizard('q-testfield', false, 0, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryTestField_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-testfield', false, 3, '| Dialog | CEM handler error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryEmptyError_Nothing()
    begin
        Initialize();

        RunWizard('q-empty', false, 0, '| Dialog |  | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-empty', false, 3, '| Dialog | CEM handler error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryWrites_Nothing()
    begin
        Initialize();

        RunWizard('q-write', false, 0, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryWrites_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-write', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryWritesThenError_Nothing()
    begin
        Initialize();

        RunWizard('q-writeerr', false, 0, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-writeerr', false, 3, '| Dialog | CEM handler error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryCommits_Nothing()
    begin
        Initialize();

        RunWizard('q-commit', false, 0, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryCommits_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-commit', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryConfirm_Nothing()
    begin
        Initialize();

        RunWizard('q-confirm', false, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryConfirm_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-confirm', false, 3, '| Dialog | CEM handler error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryConfirmFalse_Nothing()
    begin
        Initialize();

        RunWizard('q-confirmveto', false, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryConfirmFalse_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-confirmveto', false, 3, '| Dialog | CEM handler error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryMessage_Nothing()
    begin
        Initialize();

        RunWizard('q-message', false, 0, '| TestWrapped | Unhandled UI: Message CEM query message | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_QueryMessage_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-message', false, 3, '| Dialog | CEM handler error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseTestField_Nothing()
    begin
        Initialize();

        RunWizard('c-testfield', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseTestField_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-testfield', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseEmptyError_Nothing()
    begin
        Initialize();

        RunWizard('c-empty', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-empty', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseWrites_Nothing()
    begin
        Initialize();

        RunWizard('c-write', false, 0, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseWrites_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-write', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseWritesThenError_Nothing()
    begin
        Initialize();

        RunWizard('c-writeerr', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-writeerr', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseCommits_Nothing()
    begin
        Initialize();

        RunWizard('c-commit', false, 0, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseCommits_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-commit', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseMessage_Nothing()
    begin
        Initialize();

        RunWizard('c-message', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseMessage_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-message', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseStrMenu_Nothing()
    begin
        Initialize();

        RunWizard('c-strmenu', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseStrMenu_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-strmenu', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseErrorInfo_Nothing()
    begin
        Initialize();

        RunWizard('c-errorinfo', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Error_CloseErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-errorinfo', false, 3, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryFalse_Nothing()
    begin
        Initialize();

        RunWizard('q-veto', true, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryFalse_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-veto', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryTestField_Nothing()
    begin
        Initialize();

        RunWizard('q-testfield', true, 0, '| MissingUIHandler | Unhandled UI: Message Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryTestField_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-testfield', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryEmptyError_Nothing()
    begin
        Initialize();

        RunWizard('q-empty', true, 0, '| Dialog |  | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-empty', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryWrites_Nothing()
    begin
        Initialize();

        RunWizard('q-write', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryWrites_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-write', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryWritesThenError_Nothing()
    begin
        Initialize();

        RunWizard('q-writeerr', true, 0, '| MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-writeerr', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryCommits_Nothing()
    begin
        Initialize();

        RunWizard('q-commit', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryCommits_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-commit', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryConfirm_Nothing()
    begin
        Initialize();

        RunWizard('q-confirm', true, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryConfirm_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-confirm', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryConfirmFalse_Nothing()
    begin
        Initialize();

        RunWizard('q-confirmveto', true, 0, '| TestWrapped | Unhandled UI: Confirm CEM query confirm? | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryConfirmFalse_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-confirmveto', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryMessage_Nothing()
    begin
        Initialize();

        RunWizard('q-message', true, 0, '| TestWrapped | Unhandled UI: Message CEM query message | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_QueryMessage_ViaCodeunit()
    begin
        Initialize();

        RunWizard('q-message', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseTestField_Nothing()
    begin
        Initialize();

        RunWizard('c-testfield', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Name must have a value in CEM Row: Code=. It cannot be zero or empty. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseTestField_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-testfield', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseEmptyError_Nothing()
    begin
        Initialize();

        RunWizard('c-empty', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-empty', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseWrites_Nothing()
    begin
        Initialize();

        RunWizard('c-write', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseWrites_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-write', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseWritesThenError_Nothing()
    begin
        Initialize();

        RunWizard('c-writeerr', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-writeerr', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseCommits_Nothing()
    begin
        Initialize();

        RunWizard('c-commit', true, 0, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseCommits_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-commit', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2 L8=8');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseMessage_Nothing()
    begin
        Initialize();

        RunWizard('c-message', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Message CEM close message | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseMessage_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-message', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseStrMenu_Nothing()
    begin
        Initialize();

        RunWizard('c-strmenu', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: StrMenu a,b | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseStrMenu_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-strmenu', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseErrorInfo_Nothing()
    begin
        Initialize();

        RunWizard('c-errorinfo', true, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close info | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds')]
    procedure WizardRun_Cancel_CloseErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunWizard('c-errorinfo', true, 3, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,ConfirmAnswered')]
    procedure WizardRun_Error_CloseConfirm_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunWizard('c-confirm', false, 0, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; H-confirm CEM close confirm?; C-wizard confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,ConfirmAnswered')]
    procedure WizardRun_Error_QueryConfirm_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunWizard('q-confirm', false, 0, '| Dialog | CEM handler error | Q-wizard OK; H-confirm CEM query confirm?; Q-yes; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,ConfirmAnswered')]
    procedure WizardRun_Error_QueryConfirmFalse_Nothing_ConfirmAnswered()
    begin
        Initialize();

        RunWizard('q-confirmveto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-wizard OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,ConfirmWrites')]
    procedure WizardRun_Error_CloseConfirm_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunWizard('c-confirm', false, 0, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; H-confirm CEM close confirm?; C-wizard confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,ConfirmWrites')]
    procedure WizardRun_Error_QueryConfirm_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunWizard('q-confirm', false, 0, '| Dialog | CEM handler error | Q-wizard OK; H-confirm CEM query confirm?; Q-yes; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,ConfirmWrites')]
    procedure WizardRun_Error_QueryConfirmFalse_Nothing_ConfirmWrites()
    begin
        Initialize();

        RunWizard('q-confirmveto', false, 0, '| FormCloseNotAllowed | The page cannot be closed at this time. | Q-wizard OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,ConfirmRaises')]
    procedure WizardRun_Error_CloseConfirm_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunWizard('c-confirm', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM confirm handler error | Q-wizard OK; C-wizard; H-confirm CEM close confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,ConfirmRaises')]
    procedure WizardRun_Error_QueryConfirm_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunWizard('q-confirm', false, 0, '| TestWrapped:Dialog | CEM confirm handler error | Q-wizard OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,ConfirmRaises')]
    procedure WizardRun_Error_QueryConfirmFalse_Nothing_ConfirmRaises()
    begin
        Initialize();

        RunWizard('q-confirmveto', false, 0, '| TestWrapped:Dialog | CEM confirm handler error | Q-wizard OK; H-confirm CEM query confirm?; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,MessageTaken')]
    procedure WizardRun_Error_QueryError_Nothing_MessageTaken()
    begin
        Initialize();

        RunWizard('q-error', false, 0, '| Dialog | CEM query close error | Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,MessageTaken')]
    procedure WizardRun_Error_CloseMessage_Nothing_MessageTaken()
    begin
        Initialize();

        RunWizard('c-message', false, 0, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,MessageTaken')]
    procedure WizardRun_Error_QueryMessage_Nothing_MessageTaken()
    begin
        Initialize();

        RunWizard('q-message', false, 0, '| Dialog | CEM handler error | Q-wizard OK; H-message CEM query message; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,MessageWrites')]
    procedure WizardRun_Error_QueryError_Nothing_MessageWrites()
    begin
        Initialize();

        RunWizard('q-error', false, 0, '| Dialog | CEM query close error | Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,MessageWrites')]
    procedure WizardRun_Error_CloseMessage_Nothing_MessageWrites()
    begin
        Initialize();

        RunWizard('c-message', false, 0, '| Dialog | CEM handler error | Q-wizard OK; C-wizard; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,MessageWrites')]
    procedure WizardRun_Error_QueryMessage_Nothing_MessageWrites()
    begin
        Initialize();

        RunWizard('q-message', false, 0, '| Dialog | CEM handler error | Q-wizard OK; H-message CEM query message; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,MessageRaises')]
    procedure WizardRun_Error_QueryError_Nothing_MessageRaises()
    begin
        Initialize();

        RunWizard('q-error', false, 0, '| TestWrapped:Dialog | CEM message handler error | Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,MessageRaises')]
    procedure WizardRun_Error_CloseMessage_Nothing_MessageRaises()
    begin
        Initialize();

        RunWizard('c-message', false, 0, '| TestWrapped | One or more errors occurred while closing the page.\\CEM message handler error | Q-wizard OK; C-wizard; H-message CEM close message; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardEnds,MessageRaises')]
    procedure WizardRun_Error_QueryMessage_Nothing_MessageRaises()
    begin
        Initialize();

        RunWizard('q-message', false, 0, '| TestWrapped:Dialog | CEM message handler error | Q-wizard OK; H-message CEM query message; | R1=start/ (1 rows) L1=1 L2=2');
    end;
}

// What the close triggers of the three pages do, and the runs from a procedure.
codeunit 88317 "CEM Ends"
{
    SingleInstance = true;

    var
        Cfg: Codeunit "CEM Cfg";
        Source: Text;
        HandlerCancels: Boolean;
        HandlerWrites: Boolean;

    procedure Set(NewSource: Text; NewCancels: Boolean; NewWrites: Boolean)
    begin
        Source := NewSource;
        HandlerCancels := NewCancels;
        HandlerWrites := NewWrites;
    end;

    procedure Cancels(): Boolean
    begin
        exit(HandlerCancels);
    end;

    procedure Writes(): Boolean
    begin
        exit(HandlerWrites);
    end;

    procedure AddLine(LineNo: Integer)
    var
        Line: Record "CEM Line";
    begin
        Line.DocCode := 'R1';
        Line.LineNo := LineNo;
        Line.Qty := LineNo;
        Line.Insert();
    end;

    procedure Query(Where: Text; CloseAction: Action): Boolean
    begin
        Cfg.Add('Q-' + Where + ' ' + Format(CloseAction));
        case Source of
            'q-error':
                Error('CEM query close error');
            'q-veto':
                exit(false);
            'q-testfield':
                NoName();
            'q-empty':
                Error('');
            'q-write':
                AddLine(8);
            'q-writeerr':
                begin
                    AddLine(8);
                    Error('CEM query close error');
                end;
            'q-commit':
                begin
                    AddLine(8);
                    Commit();
                end;
            'q-confirm':
                if Confirm('CEM query confirm?') then
                    Cfg.Add('Q-yes');
            'q-confirmveto':
                exit(not Confirm('CEM query confirm?'));
            'q-message':
                Message('CEM query message');
        end;
        exit(true);
    end;

    procedure Closed(Where: Text)
    var
        Info: ErrorInfo;
        Answer: Boolean;
    begin
        Cfg.Add('C-' + Where);
        case Source of
            'c-testfield':
                NoName();
            'c-empty':
                Error('');
            'c-write':
                AddLine(8);
            'c-writeerr':
                begin
                    AddLine(8);
                    Error('CEM close page error');
                end;
            'c-commit':
                begin
                    AddLine(8);
                    Commit();
                end;
            'c-message':
                Message('CEM close message');
            'c-strmenu':
                if StrMenu('a,b') = 1 then;
            'c-errorinfo':
                begin
                    Info.Message := 'CEM close info';
                    Error(Info);
                end;
            'c-confirm':
                begin
                    Answer := Confirm('CEM close confirm?');
                    Cfg.Add('C-' + Where + ' confirm=' + Format(Answer));
                end;
        end;
    end;

    procedure Modified(Where: Text; NewName: Text)
    begin
        Cfg.Add('M-' + Where + ' ' + NewName);
    end;

    procedure Inserted(Where: Text; NewName: Text)
    begin
        Cfg.Add('I-' + Where + ' ' + NewName);
    end;

    procedure RunCard(var Row: Record "CEM Row")
    begin
        Page.Run(Page::"CEM Ends Card", Row);
    end;

    procedure RunCardVar(var Row: Record "CEM Row")
    var
        PageVar: Page "CEM Ends Card";
    begin
        PageVar.SetRecord(Row);
        PageVar.Run();
    end;

    procedure RunList(var Row: Record "CEM Row")
    begin
        Page.Run(Page::"CEM Ends List", Row);
    end;

    procedure RunWizard(var Row: Record "CEM Row")
    var
        PageVar: Page "CEM Ends Wizard";
    begin
        PageVar.SetRecord(Row);
        PageVar.Run();
    end;

    local procedure NoName()
    var
        Row: Record "CEM Row";
    begin
        Row.TestField(Name);
    end;
}

page 88315 "CEM Ends Card"
{
    PageType = Card;
    SourceTable = "CEM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    var
        Ends: Codeunit "CEM Ends";

    trigger OnModifyRecord(): Boolean
    begin
        Ends.Modified('card', Rec.Name);
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Ends.Inserted('card', Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Ends.Query('card', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Ends.Closed('card');
    end;
}

page 88316 "CEM Ends List"
{
    PageType = List;
    SourceTable = "CEM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Ends: Codeunit "CEM Ends";

    trigger OnModifyRecord(): Boolean
    begin
        Ends.Modified('list', Rec.Name);
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Ends.Inserted('list', Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Ends.Query('list', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Ends.Closed('list');
    end;
}

page 88317 "CEM Ends Wizard"
{
    PageType = NavigatePage;
    SourceTable = "CEM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionNext)
            {
                ApplicationArea = All;
                InFooterBar = true;

                trigger OnAction()
                var
                    Cfg: Codeunit "CEM Cfg";
                begin
                    Cfg.Add('A-next');
                end;
            }
        }
    }

    var
        Ends: Codeunit "CEM Ends";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Ends.Query('wizard', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Ends.Closed('wizard');
    end;
}
