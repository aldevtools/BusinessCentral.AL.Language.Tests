// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application#handler-methods
// Scope: in-scope
// local object: the handlers, and the codeunit they call beside the close, are what is under test; a report with and one without a request page
// Fixtures used: Assert (60021); the CEM fixtures of CemFixtures.al (objects 99500..99512, codeunit 99512 sets the scene); page 88306
//   "CEM Caught Plain" of CemCaughtElsewhereTests.al
// Probe (al-runner issue 10306): what a PageHandler of Page.Run does beside the close of its page.
//   CemPageHandlerTests.al (datatypes/testpage/data-type) has the closes with a handler that does nothing else, and with no other handler bound.
// Area: HOW the page closes x WHAT happens beside it; every cell is one test, <page run>_<handler>_<failure>_<beside>:
//   - page runs: the card by its id, the card from a variable, the list by its id, the wizard from a variable;
//   - the handler returns, invokes OK, Cancel (not on the page) or Close, types a value (returns or OK), types a value the table refuses,
//     raises an error;
//   - failure: none, OnQueryClosePage raises, OnClosePage raises, OnClosePage asks a Confirm, OnModifyRecord raises;
//   - beside: Nothing; a write of another table or the page's table, of the page's own row, committed, rolled into Codeunit.Run, in a
//     temporary table, over no row, a lock, a write pending before the run (of another row or the page's own),
//     a write between the typed value and the end (AfterTyping); a Confirm, Message, StrMenu, modal page, page, request page,
//     report, notification, recall, hyperlink, filter page or session settings call with its handler bound; the run in a procedure of another
//     codeunit (ViaCodeunit).
// Measured: what happens beside the close changes nothing, with these exceptions.
//   - A bound ConfirmHandler answers the Confirm of OnClosePage. A bound MessageHandler gets the error of OnQueryClosePage; after OK the
//     page then stays open and the platform asks again.
//   - The page's own row was written or deleted beside a typed value: the save of the value ends the close.
//   - After the handler raised an error, GetLastErrorText gives the error raised last, also one the close dropped, when Page.Run stands in
//     the asserterror itself. With the run in a procedure it gives the handler's error.
// The tests that call Close while a MessageHandler takes the error of OnQueryClosePage are last: BC leaves their page open, and it
//   closes in the next Page.Run of the codeunit.
// Skipped: an HttpClientHandler; a close trigger that writes; Page.RunModal. On the card ten kinds of beside come with every close and the
//   others with six closes; on the other pages five kinds. "CEM Run Beside Own Row Tests" has the page's own row written before the run.
// BC versions: 28.5 (local W1 container).

codeunit 88308 "CEM Run Beside Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Beside: Codeunit "CEM Beside";
        Runs: Codeunit "CEM Beside Runs";
        What: Integer;

    local procedure Initialize()
    begin
        What := 0;
        Help.Setup('none', '', 0);
    end;

    local procedure Start(Source: Text; Scope: Text; Mode: Integer; NewWhat: Integer)
    begin
        What := NewWhat;
        Help.Setup(Source, Scope, Mode);
        if What in [40 .. 49] then
            Beside.Act(What);
    end;

    // How the run ended: what it returned with (the triggers and the rows then, when it came back) | the error code | the error text |
    // the triggers and handlers | the rows after the error took back what was not committed.
    local procedure Check(Seen: Text; Expected: Text)
    begin
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Help.Names();
        Cfg.Quiet();
        Assert.AreEqual(Expected, Seen, 'how the run ended, the triggers and the rows');
    end;

    local procedure RunCard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCard(Row)
            else begin
                Page.Run(Page::"CEM Card", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure TypeName(var P: TestPage "CEM Card"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure CardRun(var P: TestPage "CEM Card")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    [ConfirmHandler]
    procedure ConfirmAnswered(Question: Text; var Reply: Boolean)
    begin
        Cfg.Add('H-confirm ' + Question);
        Reply := true;
    end;

    [MessageHandler]
    procedure MessageTaken(Text: Text)
    begin
        Cfg.Add('H-message ' + Text);
    end;

    [StrMenuHandler]
    procedure MenuAnswered(Options: Text; var Choice: Integer; Instruction: Text)
    begin
        Choice := 1;
    end;

    [ModalPageHandler]
    procedure PlainModal(var P: TestPage "CEM Caught Plain")
    begin
    end;

    [PageHandler]
    procedure PlainRun(var P: TestPage "CEM Caught Plain")
    begin
    end;

    [RequestPageHandler]
    procedure RequestCancelled(var R: TestRequestPage "CEM Beside Asks")
    begin
        R.Cancel().Invoke();
    end;

    [ReportHandler]
    procedure ReportTaken(var R: Report "CEM Beside Quiet")
    begin
    end;

    [SendNotificationHandler]
    procedure NotificationTaken(var N: Notification): Boolean
    begin
        exit(true);
    end;

    [RecallNotificationHandler]
    procedure RecallTaken(var N: Notification): Boolean
    begin
        exit(true);
    end;

    [HyperlinkHandler]
    procedure LinkTaken(Url: Text[1024])
    begin
    end;

    [SessionSettingsHandler]
    procedure SettingsTaken(var Sett: SessionSettings): Boolean
    begin
        exit(true);
    end;

    [FilterPageHandler]
    procedure FilterAnswered(var R1: RecordRef): Boolean
    begin
        exit(true);
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 0, 4, 'ran Q-card OK; C-card; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 0, 7, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 0, 40, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 0, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_NoError_Message()
    begin
        Initialize();

        RunCard('none', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 0, 52, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_Nothing()
    begin
        Initialize();

        RunCard('query', 0, 0, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 0, 1, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ModifyOther()
    begin
        Initialize();

        RunCard('query', 0, 2, 'ran Q-card OK; R1=start/ (1 rows) L1=7 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_DeleteOther()
    begin
        Initialize();

        RunCard('query', 0, 3, 'ran Q-card OK; R1=start/ (1 rows) L1=1 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertOwn()
    begin
        Initialize();

        RunCard('query', 0, 4, 'ran Q-card OK; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('query', 0, 5, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('query', 0, 6, 'ran Q-card OK; (0 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertCommit()
    begin
        Initialize();

        RunCard('query', 0, 7, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_Commit()
    begin
        Initialize();

        RunCard('query', 0, 8, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertTemp()
    begin
        Initialize();

        RunCard('query', 0, 9, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ModifyAllNoRow()
    begin
        Initialize();

        RunCard('query', 0, 10, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_RunWrites()
    begin
        Initialize();

        RunCard('query', 0, 11, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertOwnDelete()
    begin
        Initialize();

        RunCard('query', 0, 13, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_LockTable()
    begin
        Initialize();

        RunCard('query', 0, 14, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('query', 0, 40, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_QueryError_Confirm()
    begin
        Initialize();

        RunCard('query', 0, 20, 'ran H-confirm CW confirm?; Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_QueryError_Message()
    begin
        Initialize();

        RunCard('query', 0, 21, 'ran H-message CW message; Q-card OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MenuAnswered')]
    procedure CardRun_Returns_QueryError_StrMenu()
    begin
        Initialize();

        RunCard('query', 0, 22, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Returns_QueryError_Modal()
    begin
        Initialize();

        RunCard('query', 0, 23, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainRun')]
    procedure CardRun_Returns_QueryError_NestedPage()
    begin
        Initialize();

        RunCard('query', 0, 24, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,RequestCancelled')]
    procedure CardRun_Returns_QueryError_RequestPage()
    begin
        Initialize();

        RunCard('query', 0, 25, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ReportTaken')]
    procedure CardRun_Returns_QueryError_Report()
    begin
        Initialize();

        RunCard('query', 0, 26, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken')]
    procedure CardRun_Returns_QueryError_Notification()
    begin
        Initialize();

        RunCard('query', 0, 27, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,LinkTaken')]
    procedure CardRun_Returns_QueryError_Hyperlink()
    begin
        Initialize();

        RunCard('query', 0, 28, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,FilterAnswered')]
    procedure CardRun_Returns_QueryError_FilterPage()
    begin
        Initialize();

        RunCard('query', 0, 29, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken,RecallTaken')]
    procedure CardRun_Returns_QueryError_Recall()
    begin
        Initialize();

        RunCard('query', 0, 30, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_QueryError_ConfirmBefore()
    begin
        Initialize();

        RunCard('query', 0, 41, 'ran H-confirm CW confirm?; Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_QueryError_MessageBefore()
    begin
        Initialize();

        RunCard('query', 0, 42, 'ran H-message CW message; Q-card OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Returns_QueryError_ModalBefore()
    begin
        Initialize();

        RunCard('query', 0, 43, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ViaLocal()
    begin
        Initialize();

        RunCard('query', 0, 50, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('query', 0, 51, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('query', 0, 52, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_InsertOwnBefore()
    begin
        Initialize();

        RunCard('query', 0, 44, 'ran Q-card OK; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,SettingsTaken')]
    procedure CardRun_Returns_QueryError_Settings()
    begin
        Initialize();

        RunCard('query', 0, 31, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_Nothing()
    begin
        Initialize();

        RunCard('close', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_InsertOwn()
    begin
        Initialize();

        RunCard('close', 0, 4, 'ran Q-card OK; C-card; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_InsertCommit()
    begin
        Initialize();

        RunCard('close', 0, 7, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('close', 0, 40, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_CloseError_Confirm()
    begin
        Initialize();

        RunCard('close', 0, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_CloseError_Message()
    begin
        Initialize();

        RunCard('close', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('close', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('close', 0, 52, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCard('confirm', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_InsertOwn()
    begin
        Initialize();

        RunCard('confirm', 0, 4, 'ran Q-card OK; C-card; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_InsertCommit()
    begin
        Initialize();

        RunCard('confirm', 0, 7, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('confirm', 0, 40, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Returns_CloseConfirm_Confirm()
    begin
        Initialize();

        RunCard('confirm', 0, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Returns_CloseConfirm_Message()
    begin
        Initialize();

        RunCard('confirm', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('confirm', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('confirm', 0, 52, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 1, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 1, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 1, 4, 'ran Q-card OK; C-card; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 1, 7, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 1, 40, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Ok_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 1, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Ok_NoError_Message()
    begin
        Initialize();

        RunCard('none', 1, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 1, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 1, 52, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_QueryError_Nothing()
    begin
        Initialize();

        RunCard('query', 1, 0, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 1, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_QueryError_InsertOwn()
    begin
        Initialize();

        RunCard('query', 1, 4, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_QueryError_InsertCommit()
    begin
        Initialize();

        RunCard('query', 1, 7, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_QueryError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('query', 1, 40, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Ok_QueryError_Confirm()
    begin
        Initialize();

        RunCard('query', 1, 20, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | H-confirm CW confirm?; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Ok_QueryError_Message()
    begin
        Initialize();

        RunCard('query', 1, 21, 'ran H-message CW message; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('query', 1, 51, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_QueryError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('query', 1, 52, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_Nothing()
    begin
        Initialize();

        RunCard('close', 1, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_ModifyOther()
    begin
        Initialize();

        RunCard('close', 1, 2, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_DeleteOther()
    begin
        Initialize();

        RunCard('close', 1, 3, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_InsertOwn()
    begin
        Initialize();

        RunCard('close', 1, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('close', 1, 5, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('close', 1, 6, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_InsertCommit()
    begin
        Initialize();

        RunCard('close', 1, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_Commit()
    begin
        Initialize();

        RunCard('close', 1, 8, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_InsertTemp()
    begin
        Initialize();

        RunCard('close', 1, 9, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_ModifyAllNoRow()
    begin
        Initialize();

        RunCard('close', 1, 10, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_RunWrites()
    begin
        Initialize();

        RunCard('close', 1, 11, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_InsertOwnDelete()
    begin
        Initialize();

        RunCard('close', 1, 13, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_LockTable()
    begin
        Initialize();

        RunCard('close', 1, 14, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('close', 1, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Ok_CloseError_Confirm()
    begin
        Initialize();

        RunCard('close', 1, 20, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Ok_CloseError_Message()
    begin
        Initialize();

        RunCard('close', 1, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MenuAnswered')]
    procedure CardRun_Ok_CloseError_StrMenu()
    begin
        Initialize();

        RunCard('close', 1, 22, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Ok_CloseError_Modal()
    begin
        Initialize();

        RunCard('close', 1, 23, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainRun')]
    procedure CardRun_Ok_CloseError_NestedPage()
    begin
        Initialize();

        RunCard('close', 1, 24, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,RequestCancelled')]
    procedure CardRun_Ok_CloseError_RequestPage()
    begin
        Initialize();

        RunCard('close', 1, 25, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ReportTaken')]
    procedure CardRun_Ok_CloseError_Report()
    begin
        Initialize();

        RunCard('close', 1, 26, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken')]
    procedure CardRun_Ok_CloseError_Notification()
    begin
        Initialize();

        RunCard('close', 1, 27, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,LinkTaken')]
    procedure CardRun_Ok_CloseError_Hyperlink()
    begin
        Initialize();

        RunCard('close', 1, 28, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,FilterAnswered')]
    procedure CardRun_Ok_CloseError_FilterPage()
    begin
        Initialize();

        RunCard('close', 1, 29, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken,RecallTaken')]
    procedure CardRun_Ok_CloseError_Recall()
    begin
        Initialize();

        RunCard('close', 1, 30, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Ok_CloseError_ConfirmBefore()
    begin
        Initialize();

        RunCard('close', 1, 41, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Ok_CloseError_MessageBefore()
    begin
        Initialize();

        RunCard('close', 1, 42, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Ok_CloseError_ModalBefore()
    begin
        Initialize();

        RunCard('close', 1, 43, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_ViaLocal()
    begin
        Initialize();

        RunCard('close', 1, 50, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('close', 1, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('close', 1, 52, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_InsertOwnBefore()
    begin
        Initialize();

        RunCard('close', 1, 44, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,SettingsTaken')]
    procedure CardRun_Ok_CloseError_Settings()
    begin
        Initialize();

        RunCard('close', 1, 31, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCard('confirm', 1, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseConfirm_InsertOwn()
    begin
        Initialize();

        RunCard('confirm', 1, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseConfirm_InsertCommit()
    begin
        Initialize();

        RunCard('confirm', 1, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('confirm', 1, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Ok_CloseConfirm_Confirm()
    begin
        Initialize();

        RunCard('confirm', 1, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Ok_CloseConfirm_Message()
    begin
        Initialize();

        RunCard('confirm', 1, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('confirm', 1, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseConfirm_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('confirm', 1, 52, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 2, 0, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 2, 1, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 2, 4, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 2, 7, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 2, 40, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Cancel_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 2, 20, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Cancel_NoError_Message()
    begin
        Initialize();

        RunCard('none', 2, 21, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 2, 52, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_QueryError_Nothing()
    begin
        Initialize();

        RunCard('query', 2, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 2, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_QueryError_InsertOwn()
    begin
        Initialize();

        RunCard('query', 2, 4, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_QueryError_InsertCommit()
    begin
        Initialize();

        RunCard('query', 2, 7, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_QueryError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('query', 2, 40, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Cancel_QueryError_Confirm()
    begin
        Initialize();

        RunCard('query', 2, 20, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | H-confirm CW confirm?; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Cancel_QueryError_Message()
    begin
        Initialize();

        RunCard('query', 2, 21, ' | Dialog | CEM query close error | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('query', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_QueryError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('query', 2, 52, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseError_Nothing()
    begin
        Initialize();

        RunCard('close', 2, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseError_InsertOwn()
    begin
        Initialize();

        RunCard('close', 2, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseError_InsertCommit()
    begin
        Initialize();

        RunCard('close', 2, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('close', 2, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Cancel_CloseError_Confirm()
    begin
        Initialize();

        RunCard('close', 2, 20, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Cancel_CloseError_Message()
    begin
        Initialize();

        RunCard('close', 2, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('close', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('close', 2, 52, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCard('confirm', 2, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseConfirm_InsertOwn()
    begin
        Initialize();

        RunCard('confirm', 2, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseConfirm_InsertCommit()
    begin
        Initialize();

        RunCard('confirm', 2, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('confirm', 2, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Cancel_CloseConfirm_Confirm()
    begin
        Initialize();

        RunCard('confirm', 2, 20, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Cancel_CloseConfirm_Message()
    begin
        Initialize();

        RunCard('confirm', 2, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('confirm', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseConfirm_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('confirm', 2, 52, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 3, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 3, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 3, 4, 'ran Q-card OK; C-card; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 3, 7, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 3, 40, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Close_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 3, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Close_NoError_Message()
    begin
        Initialize();

        RunCard('none', 3, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 3, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 3, 52, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_QueryError_Nothing()
    begin
        Initialize();

        RunCard('query', 3, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 3, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_QueryError_InsertOwn()
    begin
        Initialize();

        RunCard('query', 3, 4, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_QueryError_InsertCommit()
    begin
        Initialize();

        RunCard('query', 3, 7, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_QueryError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('query', 3, 40, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Close_QueryError_Confirm()
    begin
        Initialize();

        RunCard('query', 3, 20, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | H-confirm CW confirm?; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('query', 3, 51, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_QueryError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('query', 3, 52, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseError_Nothing()
    begin
        Initialize();

        RunCard('close', 3, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 3, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseError_InsertOwn()
    begin
        Initialize();

        RunCard('close', 3, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseError_InsertCommit()
    begin
        Initialize();

        RunCard('close', 3, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('close', 3, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Close_CloseError_Confirm()
    begin
        Initialize();

        RunCard('close', 3, 20, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Close_CloseError_Message()
    begin
        Initialize();

        RunCard('close', 3, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('close', 3, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('close', 3, 52, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCard('confirm', 3, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 3, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseConfirm_InsertOwn()
    begin
        Initialize();

        RunCard('confirm', 3, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseConfirm_InsertCommit()
    begin
        Initialize();

        RunCard('confirm', 3, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('confirm', 3, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Close_CloseConfirm_Confirm()
    begin
        Initialize();

        RunCard('confirm', 3, 20, 'ran H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Close_CloseConfirm_Message()
    begin
        Initialize();

        RunCard('confirm', 3, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('confirm', 3, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseConfirm_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('confirm', 3, 52, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 7, 0, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 7, 1, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_ModifyOther()
    begin
        Initialize();

        RunCard('none', 7, 2, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_DeleteOther()
    begin
        Initialize();

        RunCard('none', 7, 3, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 7, 4, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('none', 7, 5, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('none', 7, 6, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 7, 7, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_Commit()
    begin
        Initialize();

        RunCard('none', 7, 8, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_InsertTemp()
    begin
        Initialize();

        RunCard('none', 7, 9, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_ModifyAllNoRow()
    begin
        Initialize();

        RunCard('none', 7, 10, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_RunWrites()
    begin
        Initialize();

        RunCard('none', 7, 11, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_InsertOwnDelete()
    begin
        Initialize();

        RunCard('none', 7, 13, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_LockTable()
    begin
        Initialize();

        RunCard('none', 7, 14, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 7, 40, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Error_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 7, 20, ' | Dialog | CEM handler error | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Error_NoError_Message()
    begin
        Initialize();

        RunCard('none', 7, 21, ' | Dialog | CEM handler error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MenuAnswered')]
    procedure CardRun_Error_NoError_StrMenu()
    begin
        Initialize();

        RunCard('none', 7, 22, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Error_NoError_Modal()
    begin
        Initialize();

        RunCard('none', 7, 23, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainRun')]
    procedure CardRun_Error_NoError_NestedPage()
    begin
        Initialize();

        RunCard('none', 7, 24, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,RequestCancelled')]
    procedure CardRun_Error_NoError_RequestPage()
    begin
        Initialize();

        RunCard('none', 7, 25, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ReportTaken')]
    procedure CardRun_Error_NoError_Report()
    begin
        Initialize();

        RunCard('none', 7, 26, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken')]
    procedure CardRun_Error_NoError_Notification()
    begin
        Initialize();

        RunCard('none', 7, 27, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,LinkTaken')]
    procedure CardRun_Error_NoError_Hyperlink()
    begin
        Initialize();

        RunCard('none', 7, 28, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,FilterAnswered')]
    procedure CardRun_Error_NoError_FilterPage()
    begin
        Initialize();

        RunCard('none', 7, 29, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken,RecallTaken')]
    procedure CardRun_Error_NoError_Recall()
    begin
        Initialize();

        RunCard('none', 7, 30, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Error_NoError_ConfirmBefore()
    begin
        Initialize();

        RunCard('none', 7, 41, ' | Dialog | CEM handler error | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Error_NoError_MessageBefore()
    begin
        Initialize();

        RunCard('none', 7, 42, ' | Dialog | CEM handler error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Error_NoError_ModalBefore()
    begin
        Initialize();

        RunCard('none', 7, 43, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_ViaLocal()
    begin
        Initialize();

        RunCard('none', 7, 50, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 7, 51, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 7, 52, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_InsertOwnBefore()
    begin
        Initialize();

        RunCard('none', 7, 44, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,SettingsTaken')]
    procedure CardRun_Error_NoError_Settings()
    begin
        Initialize();

        RunCard('none', 7, 31, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_Nothing()
    begin
        Initialize();

        RunCard('query', 7, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 7, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_ModifyOther()
    begin
        Initialize();

        RunCard('query', 7, 2, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_DeleteOther()
    begin
        Initialize();

        RunCard('query', 7, 3, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_InsertOwn()
    begin
        Initialize();

        RunCard('query', 7, 4, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('query', 7, 5, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('query', 7, 6, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_InsertCommit()
    begin
        Initialize();

        RunCard('query', 7, 7, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_Commit()
    begin
        Initialize();

        RunCard('query', 7, 8, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_InsertTemp()
    begin
        Initialize();

        RunCard('query', 7, 9, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_ModifyAllNoRow()
    begin
        Initialize();

        RunCard('query', 7, 10, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_RunWrites()
    begin
        Initialize();

        RunCard('query', 7, 11, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_InsertOwnDelete()
    begin
        Initialize();

        RunCard('query', 7, 13, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_LockTable()
    begin
        Initialize();

        RunCard('query', 7, 14, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('query', 7, 40, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Error_QueryError_Confirm()
    begin
        Initialize();

        RunCard('query', 7, 20, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | H-confirm CW confirm?; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Error_QueryError_Message()
    begin
        Initialize();

        RunCard('query', 7, 21, ' | Dialog | CEM query close error | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MenuAnswered')]
    procedure CardRun_Error_QueryError_StrMenu()
    begin
        Initialize();

        RunCard('query', 7, 22, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Error_QueryError_Modal()
    begin
        Initialize();

        RunCard('query', 7, 23, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainRun')]
    procedure CardRun_Error_QueryError_NestedPage()
    begin
        Initialize();

        RunCard('query', 7, 24, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,RequestCancelled')]
    procedure CardRun_Error_QueryError_RequestPage()
    begin
        Initialize();

        RunCard('query', 7, 25, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ReportTaken')]
    procedure CardRun_Error_QueryError_Report()
    begin
        Initialize();

        RunCard('query', 7, 26, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken')]
    procedure CardRun_Error_QueryError_Notification()
    begin
        Initialize();

        RunCard('query', 7, 27, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,LinkTaken')]
    procedure CardRun_Error_QueryError_Hyperlink()
    begin
        Initialize();

        RunCard('query', 7, 28, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,FilterAnswered')]
    procedure CardRun_Error_QueryError_FilterPage()
    begin
        Initialize();

        RunCard('query', 7, 29, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken,RecallTaken')]
    procedure CardRun_Error_QueryError_Recall()
    begin
        Initialize();

        RunCard('query', 7, 30, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Error_QueryError_ConfirmBefore()
    begin
        Initialize();

        RunCard('query', 7, 41, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | H-confirm CW confirm?; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Error_QueryError_MessageBefore()
    begin
        Initialize();

        RunCard('query', 7, 42, ' | Dialog | CEM query close error | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_Error_QueryError_ModalBefore()
    begin
        Initialize();

        RunCard('query', 7, 43, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_ViaLocal()
    begin
        Initialize();

        RunCard('query', 7, 50, ' | Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('query', 7, 51, ' | Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('query', 7, 52, ' | Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_InsertOwnBefore()
    begin
        Initialize();

        RunCard('query', 7, 44, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,SettingsTaken')]
    procedure CardRun_Error_QueryError_Settings()
    begin
        Initialize();

        RunCard('query', 7, 31, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseError_Nothing()
    begin
        Initialize();

        RunCard('close', 7, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseError_InsertOwn()
    begin
        Initialize();

        RunCard('close', 7, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseError_InsertCommit()
    begin
        Initialize();

        RunCard('close', 7, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('close', 7, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Error_CloseError_Confirm()
    begin
        Initialize();

        RunCard('close', 7, 20, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-confirm CW confirm?; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Error_CloseError_Message()
    begin
        Initialize();

        RunCard('close', 7, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('close', 7, 51, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('close', 7, 52, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCard('confirm', 7, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseConfirm_InsertOwn()
    begin
        Initialize();

        RunCard('confirm', 7, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseConfirm_InsertCommit()
    begin
        Initialize();

        RunCard('confirm', 7, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('confirm', 7, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_Error_CloseConfirm_Confirm()
    begin
        Initialize();

        RunCard('confirm', 7, 20, ' | Dialog | CEM handler error | H-confirm CW confirm?; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Error_CloseConfirm_Message()
    begin
        Initialize();

        RunCard('confirm', 7, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('confirm', 7, 51, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseConfirm_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('confirm', 7, 52, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 4, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 4, 4, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 4, 7, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 4, 40, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditReturns_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 4, 20, 'ran H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_NoError_Message()
    begin
        Initialize();

        RunCard('none', 4, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 4, 51, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 4, 52, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 60, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 61, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 62, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 63, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_NoError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('none', 4, 64, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_Nothing()
    begin
        Initialize();

        RunCard('query', 4, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_ModifyOther()
    begin
        Initialize();

        RunCard('query', 4, 2, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=7 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_DeleteOther()
    begin
        Initialize();

        RunCard('query', 4, 3, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertOwn()
    begin
        Initialize();

        RunCard('query', 4, 4, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('query', 4, 5, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('query', 4, 6, 'ran M-card EDIT; T-mod R1 EDIT; (0 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertCommit()
    begin
        Initialize();

        RunCard('query', 4, 7, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_Commit()
    begin
        Initialize();

        RunCard('query', 4, 8, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertTemp()
    begin
        Initialize();

        RunCard('query', 4, 9, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_ModifyAllNoRow()
    begin
        Initialize();

        RunCard('query', 4, 10, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_RunWrites()
    begin
        Initialize();

        RunCard('query', 4, 11, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertOwnDelete()
    begin
        Initialize();

        RunCard('query', 4, 13, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_LockTable()
    begin
        Initialize();

        RunCard('query', 4, 14, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('query', 4, 40, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditReturns_QueryError_Confirm()
    begin
        Initialize();

        RunCard('query', 4, 20, 'ran H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_QueryError_Message()
    begin
        Initialize();

        RunCard('query', 4, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MenuAnswered')]
    procedure CardRun_EditReturns_QueryError_StrMenu()
    begin
        Initialize();

        RunCard('query', 4, 22, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_EditReturns_QueryError_Modal()
    begin
        Initialize();

        RunCard('query', 4, 23, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainRun')]
    procedure CardRun_EditReturns_QueryError_NestedPage()
    begin
        Initialize();

        RunCard('query', 4, 24, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,RequestCancelled')]
    procedure CardRun_EditReturns_QueryError_RequestPage()
    begin
        Initialize();

        RunCard('query', 4, 25, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ReportTaken')]
    procedure CardRun_EditReturns_QueryError_Report()
    begin
        Initialize();

        RunCard('query', 4, 26, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken')]
    procedure CardRun_EditReturns_QueryError_Notification()
    begin
        Initialize();

        RunCard('query', 4, 27, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,LinkTaken')]
    procedure CardRun_EditReturns_QueryError_Hyperlink()
    begin
        Initialize();

        RunCard('query', 4, 28, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,FilterAnswered')]
    procedure CardRun_EditReturns_QueryError_FilterPage()
    begin
        Initialize();

        RunCard('query', 4, 29, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken,RecallTaken')]
    procedure CardRun_EditReturns_QueryError_Recall()
    begin
        Initialize();

        RunCard('query', 4, 30, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditReturns_QueryError_ConfirmBefore()
    begin
        Initialize();

        RunCard('query', 4, 41, 'ran H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_QueryError_MessageBefore()
    begin
        Initialize();

        RunCard('query', 4, 42, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_EditReturns_QueryError_ModalBefore()
    begin
        Initialize();

        RunCard('query', 4, 43, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_ViaLocal()
    begin
        Initialize();

        RunCard('query', 4, 50, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('query', 4, 51, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('query', 4, 52, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertOwnBefore()
    begin
        Initialize();

        RunCard('query', 4, 44, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,SettingsTaken')]
    procedure CardRun_EditReturns_QueryError_Settings()
    begin
        Initialize();

        RunCard('query', 4, 31, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('query', 4, 60, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('query', 4, 61, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('query', 4, 62, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('query', 4, 63, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_QueryError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('query', 4, 64, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_Nothing()
    begin
        Initialize();

        RunCard('close', 4, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_InsertOwn()
    begin
        Initialize();

        RunCard('close', 4, 4, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_InsertCommit()
    begin
        Initialize();

        RunCard('close', 4, 7, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('close', 4, 40, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditReturns_CloseError_Confirm()
    begin
        Initialize();

        RunCard('close', 4, 20, 'ran H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_CloseError_Message()
    begin
        Initialize();

        RunCard('close', 4, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('close', 4, 51, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('close', 4, 52, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('close', 4, 60, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('close', 4, 61, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('close', 4, 62, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('close', 4, 63, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_CloseError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('close', 4, 64, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCard('confirm', 4, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_InsertOwn()
    begin
        Initialize();

        RunCard('confirm', 4, 4, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_InsertCommit()
    begin
        Initialize();

        RunCard('confirm', 4, 7, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('confirm', 4, 40, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditReturns_CloseConfirm_Confirm()
    begin
        Initialize();

        RunCard('confirm', 4, 20, 'ran H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_CloseConfirm_Message()
    begin
        Initialize();

        RunCard('confirm', 4, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('confirm', 4, 51, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('confirm', 4, 52, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_InsertAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 4, 60, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 4, 61, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 4, 62, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 4, 63, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_CloseConfirm_MessageAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 4, 64, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_Nothing()
    begin
        Initialize();

        RunCard('modrec', 4, 0, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunCard('modrec', 4, 1, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertOwn()
    begin
        Initialize();

        RunCard('modrec', 4, 4, 'ran M-card EDIT; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('modrec', 4, 5, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('modrec', 4, 6, 'ran M-card EDIT; (0 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertCommit()
    begin
        Initialize();

        RunCard('modrec', 4, 7, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('modrec', 4, 40, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditReturns_ModifyRecordError_Confirm()
    begin
        Initialize();

        RunCard('modrec', 4, 20, 'ran H-confirm CW confirm?; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_ModifyRecordError_Message()
    begin
        Initialize();

        RunCard('modrec', 4, 21, 'ran H-message CW message; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_ViaCodeunit()
    begin
        Initialize();

        RunCard('modrec', 4, 51, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('modrec', 4, 52, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 4, 60, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 4, 61, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 4, 62, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 4, 63, 'ran M-card EDIT; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditReturns_ModifyRecordError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 4, 64, 'ran H-message CW message; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 5, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 5, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 5, 4, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 5, 7, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 5, 40, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditOk_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 5, 20, 'ran H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_NoError_Message()
    begin
        Initialize();

        RunCard('none', 5, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 5, 51, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 5, 52, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('none', 5, 60, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('none', 5, 61, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 5, 62, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 5, 63, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_NoError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('none', 5, 64, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_Nothing()
    begin
        Initialize();

        RunCard('query', 5, 0, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertOther()
    begin
        Initialize();

        RunCard('query', 5, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_ModifyOther()
    begin
        Initialize();

        RunCard('query', 5, 2, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_DeleteOther()
    begin
        Initialize();

        RunCard('query', 5, 3, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertOwn()
    begin
        Initialize();

        RunCard('query', 5, 4, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('query', 5, 5, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('query', 5, 6, ' | MissingUIHandler | Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record. | M-card EDIT; T-mod R1 EDIT; M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertCommit()
    begin
        Initialize();

        RunCard('query', 5, 7, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_Commit()
    begin
        Initialize();

        RunCard('query', 5, 8, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertTemp()
    begin
        Initialize();

        RunCard('query', 5, 9, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_ModifyAllNoRow()
    begin
        Initialize();

        RunCard('query', 5, 10, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_RunWrites()
    begin
        Initialize();

        RunCard('query', 5, 11, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertOwnDelete()
    begin
        Initialize();

        RunCard('query', 5, 13, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_LockTable()
    begin
        Initialize();

        RunCard('query', 5, 14, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('query', 5, 40, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditOk_QueryError_Confirm()
    begin
        Initialize();

        RunCard('query', 5, 20, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_QueryError_Message()
    begin
        Initialize();

        RunCard('query', 5, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MenuAnswered')]
    procedure CardRun_EditOk_QueryError_StrMenu()
    begin
        Initialize();

        RunCard('query', 5, 22, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_EditOk_QueryError_Modal()
    begin
        Initialize();

        RunCard('query', 5, 23, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainRun')]
    procedure CardRun_EditOk_QueryError_NestedPage()
    begin
        Initialize();

        RunCard('query', 5, 24, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,RequestCancelled')]
    procedure CardRun_EditOk_QueryError_RequestPage()
    begin
        Initialize();

        RunCard('query', 5, 25, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ReportTaken')]
    procedure CardRun_EditOk_QueryError_Report()
    begin
        Initialize();

        RunCard('query', 5, 26, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken')]
    procedure CardRun_EditOk_QueryError_Notification()
    begin
        Initialize();

        RunCard('query', 5, 27, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,LinkTaken')]
    procedure CardRun_EditOk_QueryError_Hyperlink()
    begin
        Initialize();

        RunCard('query', 5, 28, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,FilterAnswered')]
    procedure CardRun_EditOk_QueryError_FilterPage()
    begin
        Initialize();

        RunCard('query', 5, 29, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,NotificationTaken,RecallTaken')]
    procedure CardRun_EditOk_QueryError_Recall()
    begin
        Initialize();

        RunCard('query', 5, 30, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditOk_QueryError_ConfirmBefore()
    begin
        Initialize();

        RunCard('query', 5, 41, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_QueryError_MessageBefore()
    begin
        Initialize();

        RunCard('query', 5, 42, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,PlainModal')]
    procedure CardRun_EditOk_QueryError_ModalBefore()
    begin
        Initialize();

        RunCard('query', 5, 43, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_ViaLocal()
    begin
        Initialize();

        RunCard('query', 5, 50, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('query', 5, 51, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('query', 5, 52, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertOwnBefore()
    begin
        Initialize();

        RunCard('query', 5, 44, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,SettingsTaken')]
    procedure CardRun_EditOk_QueryError_Settings()
    begin
        Initialize();

        RunCard('query', 5, 31, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('query', 5, 60, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('query', 5, 61, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('query', 5, 62, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('query', 5, 63, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_QueryError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('query', 5, 64, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_Nothing()
    begin
        Initialize();

        RunCard('close', 5, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_InsertOther()
    begin
        Initialize();

        RunCard('close', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_InsertOwn()
    begin
        Initialize();

        RunCard('close', 5, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_InsertCommit()
    begin
        Initialize();

        RunCard('close', 5, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('close', 5, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditOk_CloseError_Confirm()
    begin
        Initialize();

        RunCard('close', 5, 20, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_CloseError_Message()
    begin
        Initialize();

        RunCard('close', 5, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('close', 5, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('close', 5, 52, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('close', 5, 60, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('close', 5, 61, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('close', 5, 62, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('close', 5, 63, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_CloseError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('close', 5, 64, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCard('confirm', 5, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCard('confirm', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_InsertOwn()
    begin
        Initialize();

        RunCard('confirm', 5, 4, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_InsertCommit()
    begin
        Initialize();

        RunCard('confirm', 5, 7, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_WriteBeforeRun()
    begin
        Initialize();

        RunCard('confirm', 5, 40, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditOk_CloseConfirm_Confirm()
    begin
        Initialize();

        RunCard('confirm', 5, 20, 'ran H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; H-confirm CEM close confirm?; C-card confirm=Yes; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_CloseConfirm_Message()
    begin
        Initialize();

        RunCard('confirm', 5, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('confirm', 5, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('confirm', 5, 52, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_InsertAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 5, 60, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 5, 61, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 5, 62, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 5, 63, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_CloseConfirm_MessageAfterTyping()
    begin
        Initialize();

        RunCard('confirm', 5, 64, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_Nothing()
    begin
        Initialize();

        RunCard('modrec', 5, 0, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunCard('modrec', 5, 1, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_InsertOwn()
    begin
        Initialize();

        RunCard('modrec', 5, 4, 'ran M-card EDIT; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('modrec', 5, 5, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('modrec', 5, 6, 'ran M-card EDIT; (0 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_InsertCommit()
    begin
        Initialize();

        RunCard('modrec', 5, 7, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('modrec', 5, 40, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_EditOk_ModifyRecordError_Confirm()
    begin
        Initialize();

        RunCard('modrec', 5, 20, 'ran H-confirm CW confirm?; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_ModifyRecordError_Message()
    begin
        Initialize();

        RunCard('modrec', 5, 21, 'ran H-message CW message; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_ViaCodeunit()
    begin
        Initialize();

        RunCard('modrec', 5, 51, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('modrec', 5, 52, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 5, 60, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 5, 61, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 5, 62, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 5, 63, 'ran M-card EDIT; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_EditOk_ModifyRecordError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('modrec', 5, 64, 'ran H-message CW message; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 8, 0, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 8, 1, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 8, 4, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('none', 8, 5, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('none', 8, 6, 'ran M-card FAILMOD; T-mod R1 FAILMOD; (0 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 8, 7, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 8, 40, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_RefusedReturns_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 8, 20, 'ran H-confirm CW confirm?; M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_RefusedReturns_NoError_Message()
    begin
        Initialize();

        RunCard('none', 8, 21, 'ran H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 8, 51, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 8, 52, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('none', 8, 60, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('none', 8, 61, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 8, 62, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 8, 63, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_RefusedReturns_NoError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('none', 8, 64, 'ran H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_Nothing()
    begin
        Initialize();

        RunCard('none', 9, 0, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_InsertOther()
    begin
        Initialize();

        RunCard('none', 9, 1, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_InsertOwn()
    begin
        Initialize();

        RunCard('none', 9, 4, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunCard('none', 9, 5, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_DeleteOwnRow()
    begin
        Initialize();

        RunCard('none', 9, 6, 'ran M-card FAILMOD; T-mod R1 FAILMOD; (0 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_InsertCommit()
    begin
        Initialize();

        RunCard('none', 9, 7, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_WriteBeforeRun()
    begin
        Initialize();

        RunCard('none', 9, 40, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,ConfirmAnswered')]
    procedure CardRun_RefusedOk_NoError_Confirm()
    begin
        Initialize();

        RunCard('none', 9, 20, 'ran H-confirm CW confirm?; M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-confirm CW confirm?; M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_RefusedOk_NoError_Message()
    begin
        Initialize();

        RunCard('none', 9, 21, 'ran H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 9, 51, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_ViaCodeunitInsert()
    begin
        Initialize();

        RunCard('none', 9, 52, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_InsertAfterTyping()
    begin
        Initialize();

        RunCard('none', 9, 60, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_InsertCommitAfterTyping()
    begin
        Initialize();

        RunCard('none', 9, 61, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_ModifyOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 9, 62, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_InsertOwnAfterTyping()
    begin
        Initialize();

        RunCard('none', 9, 63, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ R2=/ (2 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_RefusedOk_NoError_MessageAfterTyping()
    begin
        Initialize();

        RunCard('none', 9, 64, 'ran H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardRun_Close_QueryError_Message()
    begin
        Initialize();

        RunCard('query', 3, 21, 'ran H-message CW message; Q-card OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;
}

codeunit 88314 "CEM Run Beside Others Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Beside: Codeunit "CEM Beside";
        Runs: Codeunit "CEM Beside Runs";
        What: Integer;

    local procedure Initialize()
    begin
        What := 0;
        Help.Setup('none', '', 0);
    end;

    local procedure Start(Source: Text; Scope: Text; Mode: Integer; NewWhat: Integer)
    begin
        What := NewWhat;
        Help.Setup(Source, Scope, Mode);
        if What in [40 .. 49] then
            Beside.Act(What);
    end;

    // How the run ended: what it returned with (the triggers and the rows then, when it came back) | the error code | the error text |
    // the triggers and handlers | the rows after the error took back what was not committed.
    local procedure Check(Seen: Text; Expected: Text)
    begin
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Help.Names();
        Cfg.Quiet();
        Assert.AreEqual(Expected, Seen, 'how the run ended, the triggers and the rows');
    end;

    local procedure RunCardVar(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Card";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCardVar(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunList(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'list', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunList(Row)
            else begin
                Page.Run(Page::"CEM List", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunWizard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Wizard";
        Seen: Text;
    begin
        Start(Source, 'wizard', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunWizard(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure TypeName(var P: TestPage "CEM Card"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure CardRun(var P: TestPage "CEM Card")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM List"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure ListRun(var P: TestPage "CEM List")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM Wizard"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure WizardRun(var P: TestPage "CEM Wizard")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    [MessageHandler]
    procedure MessageTaken(Text: Text)
    begin
        Cfg.Add('H-message ' + Text);
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_NoError_Nothing()
    begin
        Initialize();

        RunCardVar('none', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Returns_NoError_Message()
    begin
        Initialize();

        RunCardVar('none', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('none', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_QueryError_Nothing()
    begin
        Initialize();

        RunCardVar('query', 0, 0, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 0, 1, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Returns_QueryError_Message()
    begin
        Initialize();

        RunCardVar('query', 0, 21, 'ran H-message CW message; Q-card OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('query', 0, 51, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseError_Nothing()
    begin
        Initialize();

        RunCardVar('close', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Returns_CloseError_Message()
    begin
        Initialize();

        RunCardVar('close', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('close', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCardVar('confirm', 0, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Returns_CloseConfirm_Message()
    begin
        Initialize();

        RunCardVar('confirm', 0, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('confirm', 0, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_NoError_Nothing()
    begin
        Initialize();

        RunCardVar('none', 1, 0, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 1, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Ok_NoError_Message()
    begin
        Initialize();

        RunCardVar('none', 1, 21, 'ran H-message CW message; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('none', 1, 51, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_QueryError_Nothing()
    begin
        Initialize();

        RunCardVar('query', 1, 0, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 1, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Ok_QueryError_Message()
    begin
        Initialize();

        RunCardVar('query', 1, 21, 'ran H-message CW message; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('query', 1, 51, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseError_Nothing()
    begin
        Initialize();

        RunCardVar('close', 1, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Ok_CloseError_Message()
    begin
        Initialize();

        RunCardVar('close', 1, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('close', 1, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCardVar('confirm', 1, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Ok_CloseConfirm_Message()
    begin
        Initialize();

        RunCardVar('confirm', 1, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('confirm', 1, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_NoError_Nothing()
    begin
        Initialize();

        RunCardVar('none', 2, 0, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 2, 1, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Cancel_NoError_Message()
    begin
        Initialize();

        RunCardVar('none', 2, 21, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('none', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_QueryError_Nothing()
    begin
        Initialize();

        RunCardVar('query', 2, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 2, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Cancel_QueryError_Message()
    begin
        Initialize();

        RunCardVar('query', 2, 21, ' | Dialog | CEM query close error | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('query', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseError_Nothing()
    begin
        Initialize();

        RunCardVar('close', 2, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Cancel_CloseError_Message()
    begin
        Initialize();

        RunCardVar('close', 2, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('close', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCardVar('confirm', 2, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Cancel_CloseConfirm_Message()
    begin
        Initialize();

        RunCardVar('confirm', 2, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('confirm', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_NoError_Nothing()
    begin
        Initialize();

        RunCardVar('none', 7, 0, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 7, 1, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Error_NoError_Message()
    begin
        Initialize();

        RunCardVar('none', 7, 21, ' | Dialog | CEM handler error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('none', 7, 51, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_QueryError_Nothing()
    begin
        Initialize();

        RunCardVar('query', 7, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 7, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Error_QueryError_Message()
    begin
        Initialize();

        RunCardVar('query', 7, 21, ' | Dialog | CEM query close error | H-message CW message; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('query', 7, 51, ' | Dialog | CEM handler error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseError_Nothing()
    begin
        Initialize();

        RunCardVar('close', 7, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Error_CloseError_Message()
    begin
        Initialize();

        RunCardVar('close', 7, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('close', 7, 51, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCardVar('confirm', 7, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_Error_CloseConfirm_Message()
    begin
        Initialize();

        RunCardVar('confirm', 7, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCardVar('confirm', 7, 51, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_NoError_Nothing()
    begin
        Initialize();

        RunList('none', 0, 0, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 0, 1, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Returns_NoError_Message()
    begin
        Initialize();

        RunList('none', 0, 21, 'ran H-message CW message; Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunList('none', 0, 51, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_QueryError_Nothing()
    begin
        Initialize();

        RunList('query', 0, 0, 'ran Q-list OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 0, 1, 'ran Q-list OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Returns_QueryError_Message()
    begin
        Initialize();

        RunList('query', 0, 21, 'ran H-message CW message; Q-list OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-list OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunList('query', 0, 51, 'ran Q-list OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseError_Nothing()
    begin
        Initialize();

        RunList('close', 0, 0, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 0, 1, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Returns_CloseError_Message()
    begin
        Initialize();

        RunList('close', 0, 21, 'ran H-message CW message; Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunList('close', 0, 51, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseConfirm_Nothing()
    begin
        Initialize();

        RunList('confirm', 0, 0, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 0, 1, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Returns_CloseConfirm_Message()
    begin
        Initialize();

        RunList('confirm', 0, 21, 'ran H-message CW message; Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunList('confirm', 0, 51, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_NoError_Nothing()
    begin
        Initialize();

        RunList('none', 1, 0, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 1, 1, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Ok_NoError_Message()
    begin
        Initialize();

        RunList('none', 1, 21, 'ran H-message CW message; Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_NoError_ViaCodeunit()
    begin
        Initialize();

        RunList('none', 1, 51, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_QueryError_Nothing()
    begin
        Initialize();

        RunList('query', 1, 0, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 1, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Ok_QueryError_Message()
    begin
        Initialize();

        RunList('query', 1, 21, 'ran H-message CW message; Q-list OK; H-message CEM query close error; Q-list OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-list OK; H-message CEM query close error; Q-list OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunList('query', 1, 51, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseError_Nothing()
    begin
        Initialize();

        RunList('close', 1, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Ok_CloseError_Message()
    begin
        Initialize();

        RunList('close', 1, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunList('close', 1, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseConfirm_Nothing()
    begin
        Initialize();

        RunList('confirm', 1, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Ok_CloseConfirm_Message()
    begin
        Initialize();

        RunList('confirm', 1, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunList('confirm', 1, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_NoError_Nothing()
    begin
        Initialize();

        RunList('none', 2, 0, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 2, 1, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Cancel_NoError_Message()
    begin
        Initialize();

        RunList('none', 2, 21, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_NoError_ViaCodeunit()
    begin
        Initialize();

        RunList('none', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_QueryError_Nothing()
    begin
        Initialize();

        RunList('query', 2, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 2, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Cancel_QueryError_Message()
    begin
        Initialize();

        RunList('query', 2, 21, ' | Dialog | CEM query close error | H-message CW message; Q-list OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunList('query', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseError_Nothing()
    begin
        Initialize();

        RunList('close', 2, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Cancel_CloseError_Message()
    begin
        Initialize();

        RunList('close', 2, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunList('close', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseConfirm_Nothing()
    begin
        Initialize();

        RunList('confirm', 2, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Cancel_CloseConfirm_Message()
    begin
        Initialize();

        RunList('confirm', 2, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunList('confirm', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_NoError_Nothing()
    begin
        Initialize();

        RunList('none', 7, 0, ' | Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 7, 1, ' | Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Error_NoError_Message()
    begin
        Initialize();

        RunList('none', 7, 21, ' | Dialog | CEM handler error | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_NoError_ViaCodeunit()
    begin
        Initialize();

        RunList('none', 7, 51, ' | Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_QueryError_Nothing()
    begin
        Initialize();

        RunList('query', 7, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 7, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Error_QueryError_Message()
    begin
        Initialize();

        RunList('query', 7, 21, ' | Dialog | CEM query close error | H-message CW message; Q-list OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunList('query', 7, 51, ' | Dialog | CEM handler error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseError_Nothing()
    begin
        Initialize();

        RunList('close', 7, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Error_CloseError_Message()
    begin
        Initialize();

        RunList('close', 7, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunList('close', 7, 51, ' | Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseConfirm_Nothing()
    begin
        Initialize();

        RunList('confirm', 7, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_Error_CloseConfirm_Message()
    begin
        Initialize();

        RunList('confirm', 7, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunList('confirm', 7, 51, ' | Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 0, 0, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 0, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Returns_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 0, 21, 'ran H-message CW message; Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('none', 0, 51, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_QueryError_Nothing()
    begin
        Initialize();

        RunWizard('query', 0, 0, 'ran Q-wizard OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 0, 1, 'ran Q-wizard OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Returns_QueryError_Message()
    begin
        Initialize();

        RunWizard('query', 0, 21, 'ran H-message CW message; Q-wizard OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('query', 0, 51, 'ran Q-wizard OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseError_Nothing()
    begin
        Initialize();

        RunWizard('close', 0, 0, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 0, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Returns_CloseError_Message()
    begin
        Initialize();

        RunWizard('close', 0, 21, 'ran H-message CW message; Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('close', 0, 51, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseConfirm_Nothing()
    begin
        Initialize();

        RunWizard('confirm', 0, 0, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 0, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Returns_CloseConfirm_Message()
    begin
        Initialize();

        RunWizard('confirm', 0, 21, 'ran H-message CW message; Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunWizard('confirm', 0, 51, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 1, 0, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 1, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Ok_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 1, 21, 'ran H-message CW message; Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_NoError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('none', 1, 51, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_QueryError_Nothing()
    begin
        Initialize();

        RunWizard('query', 1, 0, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 1, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Ok_QueryError_Message()
    begin
        Initialize();

        RunWizard('query', 1, 21, 'ran H-message CW message; Q-wizard OK; H-message CEM query close error; Q-wizard OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-wizard OK; H-message CEM query close error; Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('query', 1, 51, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseError_Nothing()
    begin
        Initialize();

        RunWizard('close', 1, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Ok_CloseError_Message()
    begin
        Initialize();

        RunWizard('close', 1, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('close', 1, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseConfirm_Nothing()
    begin
        Initialize();

        RunWizard('confirm', 1, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 1, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Ok_CloseConfirm_Message()
    begin
        Initialize();

        RunWizard('confirm', 1, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunWizard('confirm', 1, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 2, 0, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 2, 1, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Cancel_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 2, 21, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_NoError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('none', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_QueryError_Nothing()
    begin
        Initialize();

        RunWizard('query', 2, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 2, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Cancel_QueryError_Message()
    begin
        Initialize();

        RunWizard('query', 2, 21, ' | Dialog | CEM query close error | H-message CW message; Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('query', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseError_Nothing()
    begin
        Initialize();

        RunWizard('close', 2, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Cancel_CloseError_Message()
    begin
        Initialize();

        RunWizard('close', 2, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('close', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseConfirm_Nothing()
    begin
        Initialize();

        RunWizard('confirm', 2, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 2, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Cancel_CloseConfirm_Message()
    begin
        Initialize();

        RunWizard('confirm', 2, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunWizard('confirm', 2, 51, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 3, 0, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 3, 1, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Close_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 3, 21, 'ran H-message CW message; Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_NoError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('none', 3, 51, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_QueryError_Nothing()
    begin
        Initialize();

        RunWizard('query', 3, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 3, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('query', 3, 51, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseError_Nothing()
    begin
        Initialize();

        RunWizard('close', 3, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 3, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Close_CloseError_Message()
    begin
        Initialize();

        RunWizard('close', 3, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('close', 3, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseConfirm_Nothing()
    begin
        Initialize();

        RunWizard('confirm', 3, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 3, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Close_CloseConfirm_Message()
    begin
        Initialize();

        RunWizard('confirm', 3, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunWizard('confirm', 3, 51, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 7, 0, ' | Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 7, 1, ' | Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Error_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 7, 21, ' | Dialog | CEM handler error | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_NoError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('none', 7, 51, ' | Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_QueryError_Nothing()
    begin
        Initialize();

        RunWizard('query', 7, 0, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 7, 1, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Error_QueryError_Message()
    begin
        Initialize();

        RunWizard('query', 7, 21, ' | Dialog | CEM query close error | H-message CW message; Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('query', 7, 51, ' | Dialog | CEM handler error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseError_Nothing()
    begin
        Initialize();

        RunWizard('close', 7, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Error_CloseError_Message()
    begin
        Initialize();

        RunWizard('close', 7, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunWizard('close', 7, 51, ' | Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseConfirm_Nothing()
    begin
        Initialize();

        RunWizard('confirm', 7, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 7, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Error_CloseConfirm_Message()
    begin
        Initialize();

        RunWizard('confirm', 7, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunWizard('confirm', 7, 51, ' | Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_NoError_Nothing()
    begin
        Initialize();

        RunCardVar('none', 4, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('none', 4, 5, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditReturns_NoError_Message()
    begin
        Initialize();

        RunCardVar('none', 4, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_QueryError_Nothing()
    begin
        Initialize();

        RunCardVar('query', 4, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('query', 4, 5, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditReturns_QueryError_Message()
    begin
        Initialize();

        RunCardVar('query', 4, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseError_Nothing()
    begin
        Initialize();

        RunCardVar('close', 4, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('close', 4, 5, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditReturns_CloseError_Message()
    begin
        Initialize();

        RunCardVar('close', 4, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCardVar('confirm', 4, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 4, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseConfirm_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('confirm', 4, 5, 'ran M-card EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditReturns_CloseConfirm_Message()
    begin
        Initialize();

        RunCardVar('confirm', 4, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_ModifyRecordError_Nothing()
    begin
        Initialize();

        RunCardVar('modrec', 4, 0, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunCardVar('modrec', 4, 1, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_ModifyRecordError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('modrec', 4, 5, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditReturns_ModifyRecordError_Message()
    begin
        Initialize();

        RunCardVar('modrec', 4, 21, 'ran H-message CW message; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_NoError_Nothing()
    begin
        Initialize();

        RunCardVar('none', 5, 0, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 5, 1, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('none', 5, 5, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditOk_NoError_Message()
    begin
        Initialize();

        RunCardVar('none', 5, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_QueryError_Nothing()
    begin
        Initialize();

        RunCardVar('query', 5, 0, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_QueryError_InsertOther()
    begin
        Initialize();

        RunCardVar('query', 5, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('query', 5, 5, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditOk_QueryError_Message()
    begin
        Initialize();

        RunCardVar('query', 5, 21, 'ran H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; H-message CEM query close error; Q-card OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseError_Nothing()
    begin
        Initialize();

        RunCardVar('close', 5, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseError_InsertOther()
    begin
        Initialize();

        RunCardVar('close', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('close', 5, 5, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditOk_CloseError_Message()
    begin
        Initialize();

        RunCardVar('close', 5, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseConfirm_Nothing()
    begin
        Initialize();

        RunCardVar('confirm', 5, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunCardVar('confirm', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseConfirm_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('confirm', 5, 5, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditOk_CloseConfirm_Message()
    begin
        Initialize();

        RunCardVar('confirm', 5, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_ModifyRecordError_Nothing()
    begin
        Initialize();

        RunCardVar('modrec', 5, 0, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunCardVar('modrec', 5, 1, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_ModifyRecordError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('modrec', 5, 5, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_EditOk_ModifyRecordError_Message()
    begin
        Initialize();

        RunCardVar('modrec', 5, 21, 'ran H-message CW message; M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedReturns_NoError_Nothing()
    begin
        Initialize();

        RunCardVar('none', 8, 0, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedReturns_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 8, 1, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('none', 8, 5, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_RefusedReturns_NoError_Message()
    begin
        Initialize();

        RunCardVar('none', 8, 21, 'ran H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedOk_NoError_Nothing()
    begin
        Initialize();

        RunCardVar('none', 9, 0, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedOk_NoError_InsertOther()
    begin
        Initialize();

        RunCardVar('none', 9, 1, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedOk_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunCardVar('none', 9, 5, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun,MessageTaken')]
    procedure CardVarRun_RefusedOk_NoError_Message()
    begin
        Initialize();

        RunCardVar('none', 9, 21, 'ran H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_NoError_Nothing()
    begin
        Initialize();

        RunList('none', 4, 0, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 4, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunList('none', 4, 5, 'ran M-list EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditReturns_NoError_Message()
    begin
        Initialize();

        RunList('none', 4, 21, 'ran H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_QueryError_Nothing()
    begin
        Initialize();

        RunList('query', 4, 0, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 4, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunList('query', 4, 5, 'ran M-list EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditReturns_QueryError_Message()
    begin
        Initialize();

        RunList('query', 4, 21, 'ran H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseError_Nothing()
    begin
        Initialize();

        RunList('close', 4, 0, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 4, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseError_ModifyOwnRow()
    begin
        Initialize();

        RunList('close', 4, 5, 'ran M-list EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditReturns_CloseError_Message()
    begin
        Initialize();

        RunList('close', 4, 21, 'ran H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseConfirm_Nothing()
    begin
        Initialize();

        RunList('confirm', 4, 0, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 4, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseConfirm_ModifyOwnRow()
    begin
        Initialize();

        RunList('confirm', 4, 5, 'ran M-list EDIT; T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditReturns_CloseConfirm_Message()
    begin
        Initialize();

        RunList('confirm', 4, 21, 'ran H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_ModifyRecordError_Nothing()
    begin
        Initialize();

        RunList('modrec', 4, 0, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunList('modrec', 4, 1, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_ModifyRecordError_ModifyOwnRow()
    begin
        Initialize();

        RunList('modrec', 4, 5, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditReturns_ModifyRecordError_Message()
    begin
        Initialize();

        RunList('modrec', 4, 21, 'ran H-message CW message; M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_NoError_Nothing()
    begin
        Initialize();

        RunList('none', 5, 0, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 5, 1, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunList('none', 5, 5, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditOk_NoError_Message()
    begin
        Initialize();

        RunList('none', 5, 21, 'ran H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_QueryError_Nothing()
    begin
        Initialize();

        RunList('query', 5, 0, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-list EDIT; T-mod R1 EDIT; Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_QueryError_InsertOther()
    begin
        Initialize();

        RunList('query', 5, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-list EDIT; T-mod R1 EDIT; Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunList('query', 5, 5, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-list EDIT; T-mod R1 EDIT; Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditOk_QueryError_Message()
    begin
        Initialize();

        RunList('query', 5, 21, 'ran H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; H-message CEM query close error; Q-list OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; H-message CEM query close error; Q-list OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseError_Nothing()
    begin
        Initialize();

        RunList('close', 5, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseError_InsertOther()
    begin
        Initialize();

        RunList('close', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseError_ModifyOwnRow()
    begin
        Initialize();

        RunList('close', 5, 5, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditOk_CloseError_Message()
    begin
        Initialize();

        RunList('close', 5, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseConfirm_Nothing()
    begin
        Initialize();

        RunList('confirm', 5, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunList('confirm', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseConfirm_ModifyOwnRow()
    begin
        Initialize();

        RunList('confirm', 5, 5, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditOk_CloseConfirm_Message()
    begin
        Initialize();

        RunList('confirm', 5, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_ModifyRecordError_Nothing()
    begin
        Initialize();

        RunList('modrec', 5, 0, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_ModifyRecordError_InsertOther()
    begin
        Initialize();

        RunList('modrec', 5, 1, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_ModifyRecordError_ModifyOwnRow()
    begin
        Initialize();

        RunList('modrec', 5, 5, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_EditOk_ModifyRecordError_Message()
    begin
        Initialize();

        RunList('modrec', 5, 21, 'ran H-message CW message; M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedReturns_NoError_Nothing()
    begin
        Initialize();

        RunList('none', 8, 0, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedReturns_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 8, 1, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunList('none', 8, 5, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_RefusedReturns_NoError_Message()
    begin
        Initialize();

        RunList('none', 8, 21, 'ran H-message CW message; M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedOk_NoError_Nothing()
    begin
        Initialize();

        RunList('none', 9, 0, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedOk_NoError_InsertOther()
    begin
        Initialize();

        RunList('none', 9, 1, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedOk_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunList('none', 9, 5, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun,MessageTaken')]
    procedure ListRun_RefusedOk_NoError_Message()
    begin
        Initialize();

        RunList('none', 9, 21, 'ran H-message CW message; M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 4, 0, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 4, 1, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('none', 4, 5, 'ran T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_EditReturns_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 4, 21, 'ran H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_QueryError_Nothing()
    begin
        Initialize();

        RunWizard('query', 4, 0, 'ran T-mod R1 EDIT; Q-wizard OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 4, 1, 'ran T-mod R1 EDIT; Q-wizard OK; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('query', 4, 5, 'ran T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_EditReturns_QueryError_Message()
    begin
        Initialize();

        RunWizard('query', 4, 21, 'ran H-message CW message; T-mod R1 EDIT; Q-wizard OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; T-mod R1 EDIT; Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseError_Nothing()
    begin
        Initialize();

        RunWizard('close', 4, 0, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 4, 1, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseError_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('close', 4, 5, 'ran T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_EditReturns_CloseError_Message()
    begin
        Initialize();

        RunWizard('close', 4, 21, 'ran H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseConfirm_Nothing()
    begin
        Initialize();

        RunWizard('confirm', 4, 0, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 4, 1, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseConfirm_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('confirm', 4, 5, 'ran T-mod R1 EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_EditReturns_CloseConfirm_Message()
    begin
        Initialize();

        RunWizard('confirm', 4, 21, 'ran H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 5, 0, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 5, 1, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('none', 5, 5, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_EditOk_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 5, 21, 'ran H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_QueryError_Nothing()
    begin
        Initialize();

        RunWizard('query', 5, 0, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | T-mod R1 EDIT; Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_QueryError_InsertOther()
    begin
        Initialize();

        RunWizard('query', 5, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | T-mod R1 EDIT; Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_QueryError_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('query', 5, 5, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | T-mod R1 EDIT; Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_EditOk_QueryError_Message()
    begin
        Initialize();

        RunWizard('query', 5, 21, 'ran H-message CW message; T-mod R1 EDIT; Q-wizard OK; H-message CEM query close error; Q-wizard OK; H-message CEM query close error; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; T-mod R1 EDIT; Q-wizard OK; H-message CEM query close error; Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseError_Nothing()
    begin
        Initialize();

        RunWizard('close', 5, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseError_InsertOther()
    begin
        Initialize();

        RunWizard('close', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseError_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('close', 5, 5, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_EditOk_CloseError_Message()
    begin
        Initialize();

        RunWizard('close', 5, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseConfirm_Nothing()
    begin
        Initialize();

        RunWizard('confirm', 5, 0, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseConfirm_InsertOther()
    begin
        Initialize();

        RunWizard('confirm', 5, 1, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseConfirm_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('confirm', 5, 5, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_EditOk_CloseConfirm_Message()
    begin
        Initialize();

        RunWizard('confirm', 5, 21, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | H-message CW message; T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedReturns_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 8, 0, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedReturns_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 8, 1, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedReturns_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('none', 8, 5, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_RefusedReturns_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 8, 21, 'ran H-message CW message; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedOk_NoError_Nothing()
    begin
        Initialize();

        RunWizard('none', 9, 0, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedOk_NoError_InsertOther()
    begin
        Initialize();

        RunWizard('none', 9, 1, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedOk_NoError_ModifyOwnRow()
    begin
        Initialize();

        RunWizard('none', 9, 5, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_RefusedOk_NoError_Message()
    begin
        Initialize();

        RunWizard('none', 9, 21, 'ran H-message CW message; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun,MessageTaken')]
    procedure WizardRun_Close_QueryError_Message()
    begin
        Initialize();

        RunWizard('query', 3, 21, 'ran H-message CW message; Q-wizard OK; H-message CEM query close error; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | H-message CW message; Q-wizard OK; H-message CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
    end;
}

codeunit 88315 "CEM Run Beside Own Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Beside: Codeunit "CEM Beside";
        Runs: Codeunit "CEM Beside Runs";
        What: Integer;

    local procedure Initialize()
    begin
        What := 0;
        Help.Setup('none', '', 0);
    end;

    local procedure Start(Source: Text; Scope: Text; Mode: Integer; NewWhat: Integer)
    begin
        What := NewWhat;
        Help.Setup(Source, Scope, Mode);
        if What in [40 .. 49] then
            Beside.Act(What);
    end;

    // How the run ended: what it returned with (the triggers and the rows then, when it came back) | the error code | the error text |
    // the triggers and handlers | the rows after the error took back what was not committed.
    local procedure Check(Seen: Text; Expected: Text)
    begin
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Help.Names();
        Cfg.Quiet();
        Assert.AreEqual(Expected, Seen, 'how the run ended, the triggers and the rows');
    end;

    local procedure RunCard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCard(Row)
            else begin
                Page.Run(Page::"CEM Card", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunCardVar(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Card";
        Seen: Text;
    begin
        Start(Source, 'card', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunCardVar(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunList(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Start(Source, 'list', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunList(Row)
            else begin
                Page.Run(Page::"CEM List", Row);
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunWizard(Source: Text; Mode: Integer; NewWhat: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        PageVar: Page "CEM Wizard";
        Seen: Text;
    begin
        Start(Source, 'wizard', Mode, NewWhat);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            if What in [50 .. 59] then
                Runs.RunWizard(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Seen := 'ran ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure TypeName(var P: TestPage "CEM Card"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure CardRun(var P: TestPage "CEM Card")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM List"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure ListRun(var P: TestPage "CEM List")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    local procedure TypeName(var P: TestPage "CEM Wizard"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
        if What >= 60 then
            Beside.Act(What);
    end;

    [PageHandler]
    procedure WizardRun(var P: TestPage "CEM Wizard")
    begin
        if (What < 40) or (What in [50 .. 59]) then
            Beside.Act(What);
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            4:
                TypeName(P, 'EDIT');
            5:
                begin
                    TypeName(P, 'EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            8:
                TypeName(P, 'FAILMOD');
            9:
                begin
                    TypeName(P, 'FAILMOD');
                    P.OK().Invoke();
                end;
        end;
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('query', 0, 45, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('close', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Returns_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('confirm', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 1, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('query', 1, 45, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('close', 1, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Ok_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('confirm', 1, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 2, 45, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('query', 2, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('close', 2, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Cancel_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('confirm', 2, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 3, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('query', 3, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('close', 3, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Close_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('confirm', 3, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 7, 45, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('query', 7, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('close', 7, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_Error_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('confirm', 7, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 4, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('query', 4, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('close', 4, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('confirm', 4, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditReturns_ModifyRecordError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('modrec', 4, 45, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 5, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('query', 5, 45, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('close', 5, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('confirm', 5, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_EditOk_ModifyRecordError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('modrec', 5, 45, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedReturns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 8, 45, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardRun_RefusedOk_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCard('none', 9, 45, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('none', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('query', 0, 45, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('close', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Returns_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('confirm', 0, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('none', 1, 45, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('query', 1, 45, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('close', 1, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Ok_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('confirm', 1, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('none', 2, 45, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('query', 2, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('close', 2, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Cancel_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('confirm', 2, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('none', 7, 45, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('query', 7, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('close', 7, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_Error_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('confirm', 7, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('none', 0, 45, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('query', 0, 45, 'ran Q-list OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('close', 0, 45, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Returns_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunList('confirm', 0, 45, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('none', 1, 45, 'ran Q-list OK; C-list; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('query', 1, 45, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('close', 1, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Ok_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunList('confirm', 1, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('none', 2, 45, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('query', 2, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('close', 2, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Cancel_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunList('confirm', 2, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('none', 7, 45, ' | Dialog | CEM handler error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('query', 7, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('close', 7, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_Error_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunList('confirm', 7, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 0, 45, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('query', 0, 45, 'ran Q-wizard OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('close', 0, 45, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Returns_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('confirm', 0, 45, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 1, 45, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('query', 1, 45, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('close', 1, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Ok_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('confirm', 1, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 2, 45, ' | TestActionNotFound | The built-in action = Cancel is not found on the page. | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('query', 2, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('close', 2, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Cancel_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('confirm', 2, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 3, 45, 'ran Q-wizard OK; C-wizard; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('query', 3, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('close', 3, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Close_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('confirm', 3, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 7, 45, ' | Dialog | CEM handler error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('query', 7, 45, ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('close', 7, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_Error_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('confirm', 7, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('none', 4, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('query', 4, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('close', 4, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('confirm', 4, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditReturns_ModifyRecordError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('modrec', 4, 45, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('none', 5, 45, 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('query', 5, 45, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('close', 5, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('confirm', 5, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_EditOk_ModifyRecordError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('modrec', 5, 45, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedReturns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('none', 8, 45, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure CardVarRun_RefusedOk_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunCardVar('none', 9, 45, 'ran M-card FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('none', 4, 45, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('query', 4, 45, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('close', 4, 45, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunList('confirm', 4, 45, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditReturns_ModifyRecordError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('modrec', 4, 45, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('none', 5, 45, 'ran M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('query', 5, 45, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-list EDIT; T-mod R1 EDIT; Q-list OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('close', 5, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunList('confirm', 5, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-list EDIT; T-mod R1 EDIT; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_EditOk_ModifyRecordError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('modrec', 5, 45, 'ran M-list EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedReturns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('none', 8, 45, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListRun')]
    procedure ListRun_RefusedOk_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunList('none', 9, 45, 'ran M-list FAILMOD; T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-list FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 4, 45, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('query', 4, 45, 'ran T-mod R1 EDIT; Q-wizard OK; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('close', 4, 45, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditReturns_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('confirm', 4, 45, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 5, 45, 'ran T-mod R1 EDIT; Q-wizard OK; C-wizard; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_QueryError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('query', 5, 45, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | T-mod R1 EDIT; Q-wizard OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('close', 5, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_EditOk_CloseConfirm_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('confirm', 5, 45, ' | TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | T-mod R1 EDIT; Q-wizard OK; C-wizard; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedReturns_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 8, 45, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('WizardRun')]
    procedure WizardRun_RefusedOk_NoError_ModifyOwnBefore()
    begin
        Initialize();

        RunWizard('none', 9, 45, 'ran T-mod R1 FAILMOD; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;
}

// What a handler, or the test before the run, does beside the close.
codeunit 88312 "CEM Beside"
{
    procedure Act(What: Integer)
    var
        Row: Record "CEM Row";
        Line: Record "CEM Line";
        TempLine: Record "CEM Line" temporary;
        Note: Notification;
        Filters: FilterPageBuilder;
        Settings: SessionSettings;
    begin
        case What of
            1, 40, 52, 60:
                AddLine();
            2:
                begin
                    Line.Get('R1', 1);
                    Line.Qty := 7;
                    Line.Modify();
                end;
            3:
                begin
                    Line.Get('R1', 2);
                    Line.Delete();
                end;
            4, 44, 63:
                AddRow();
            5, 45, 62:
                begin
                    Row.Get('R1');
                    Row.Note := 'beside';
                    Row.Modify();
                end;
            6:
                begin
                    Row.Get('R1');
                    Row.Delete();
                end;
            7, 61:
                begin
                    AddLine();
                    Commit();
                end;
            8:
                Commit();
            9:
                begin
                    TempLine.LineNo := 1;
                    TempLine.Insert();
                end;
            10:
                begin
                    Line.SetRange(LineNo, 99);
                    Line.ModifyAll(Qty, 1);
                end;
            11:
                if not Codeunit.Run(Codeunit::"CEM Beside Writes") then
                    Error('CW not run');
            13:
                begin
                    AddRow();
                    Row.Get('R2');
                    Row.Delete();
                end;
            14:
                begin
                    Line.LockTable();
                    if Line.FindFirst() then;
                end;
            20, 41:
                if Confirm('CW confirm?') then;
            21, 42, 64:
                Message('CW message');
            22:
                if StrMenu('a,b') = 1 then;
            23, 43:
                Page.RunModal(Page::"CEM Caught Plain");
            24:
                Page.Run(Page::"CEM Caught Plain");
            25:
                Report.Run(Report::"CEM Beside Asks");
            26:
                Report.Run(Report::"CEM Beside Quiet");
            27:
                begin
                    Note.Message := 'CW note';
                    Note.Send();
                end;
            28:
                Hyperlink('https://example.com');
            29:
                begin
                    Filters.AddRecord('Line', Line);
                    Filters.RunModal();
                end;
            31:
                Settings.RequestSessionUpdate(false);
            30:
                begin
                    Note.Message := 'CW note';
                    Note.Send();
                    Note.Recall();
                end;
        end;
    end;

    local procedure AddLine()
    var
        Line: Record "CEM Line";
    begin
        Line.DocCode := 'R1';
        Line.LineNo := 9;
        Line.Qty := 9;
        Line.Insert();
    end;

    local procedure AddRow()
    var
        Row: Record "CEM Row";
    begin
        Row."Code" := 'R2';
        Row.Insert();
    end;
}

codeunit 88311 "CEM Beside Runs"
{
    procedure RunCard(var Row: Record "CEM Row")
    begin
        Page.Run(Page::"CEM Card", Row);
    end;

    procedure RunCardVar(var Row: Record "CEM Row")
    var
        PageVar: Page "CEM Card";
    begin
        PageVar.SetRecord(Row);
        PageVar.Run();
    end;

    procedure RunList(var Row: Record "CEM Row")
    begin
        Page.Run(Page::"CEM List", Row);
    end;

    procedure RunWizard(var Row: Record "CEM Row")
    var
        PageVar: Page "CEM Wizard";
    begin
        PageVar.SetRecord(Row);
        PageVar.Run();
    end;
}

codeunit 88313 "CEM Beside Writes"
{
    trigger OnRun()
    var
        Line: Record "CEM Line";
    begin
        Line.DocCode := 'R1';
        Line.LineNo := 9;
        Line.Qty := 9;
        Line.Insert();
    end;
}

report 88312 "CEM Beside Asks"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
            }
        }
    }
}

report 88313 "CEM Beside Quiet"
{
    ProcessingOnly = true;
    UsageCategory = None;
}
