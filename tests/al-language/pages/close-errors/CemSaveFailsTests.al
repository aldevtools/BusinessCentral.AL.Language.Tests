// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onmodifyrecord-page-trigger
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application#handler-methods
// Scope: in-scope
// local object: the save triggers of the pages and of their table are under test, and CEM Cfg has no switch for these errors
// Fixtures used: Assert (60021); CEM Row, CEM Line, CEM Cfg (the log) and CEM Help of CemFixtures.al
// Probe (al-runner issue 10306): the save of the typed value fails while the page of Page.Run closes.
// Area: the page run x what the PageHandler does x what the save does; every cell is one test,
//   <page run>_<handler>_<save>[_ViaCodeunit]:
//   - page run: a Card by its id, a Card from a Page variable, a List by its id, a NavigatePage from a variable;
//   - handler: types a value into the stored row (Edit) or into a new one (New), then returns, presses OK (and reads the page, presses OK again,
//     raises its own error, expects an error of OK, presses it in a procedure), raises its own error, invokes Cancel on a page that has none, or
//     calls Close();
//   - save: the page's or the table's trigger raises (Error, ErrorInfo, TestField, an empty text, after a write, after a Commit), asks a Confirm or
//     a Message no handler takes, answers false, catches an error. After an error of the handler also: OnQueryClosePage or OnClosePage fails;
//   - ViaCodeunit: the run stands in a procedure of another codeunit, not in the asserterror itself.
// Measured, for the stored row: OK raises nothing. The page stays open and can be read, and it closes without OnQueryClosePage and OnClosePage;
//   Page.Run returns and the last error is the save's. After a TestField and after an empty text each OK saves twice and the end of the
//   handler once more; after every other error nothing saves again. An error of the handler: the page saves once; in the asserterror
//   itself the save's error comes out, through a procedure the handler's. Close(): the error comes out with the code TestWrapped, a
//   TestField as itself, an empty text not at all. What the trigger committed stays.
// Not written: the NavigatePage with an error of the page (it has no OnModifyRecord here), and OK twice, caught or in a procedure besides the Card.
// BC versions: 28.5 (local W1 container).
// singleinstance-shared-on-purpose: "CEM Save" switches the pages for both test codeunits; Initialize() of every test sets all its state.
codeunit 88244 "CEM Save Fails Card Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Saves: Codeunit "CEM Save";

    local procedure Initialize()
    var
        Row: Record "CEM Save Row";
    begin
        Help.Setup('none', '', 0);
        Saves.Set('none', 0);
        Row.DeleteAll();
        Row."Code" := 'R1';
        Row.Name := 'start';
        Row.Insert();
        Commit();
        Cfg.Take();
    end;

    // The error code | the error text | the triggers, what the handler read, the return with the rows then | the rows after the error took
    // back what was not committed.
    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(
            Expected, '| ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Saves.Rows(),
            'the last error, the triggers and the rows');
    end;

    local procedure RunCard(Source: Text; Mode: Integer; InCodeunit: Boolean; Expected: Text)
    var
        Row: Record "CEM Save Row";
    begin
        Saves.Set(Source, Mode);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        ClearLastError();
        asserterror begin
            if InCodeunit then
                Saves.RunCard(Row)
            else begin
                Page.Run(Page::"CEM Save Card", Row);
            end;
            Cfg.Add('returned, last error <' + GetLastErrorCode() + '|' + GetLastErrorText() + '>');
            Cfg.Add(Saves.Rows());
            Error('returned');
        end;
        Check(Expected);
    end;

    [PageHandler]
    procedure CardSaves(var P: TestPage "CEM Save Card")
    begin
        if Saves.Mode() >= 10 then begin
            P.New();
            P."Code".SetValue('N1');
            P.Name.SetValue('NEW');
        end else
            P.Name.SetValue('EDIT');
        case Saves.Mode() of
            1, 11:
                P.OK().Invoke();
            2:
                begin
                    P.OK().Invoke();
                    Cfg.Add('after OK ' + P.Name.Value());
                end;
            3:
                begin
                    P.OK().Invoke();
                    Cfg.Add('second OK');
                    P.OK().Invoke();
                end;
            4:
                begin
                    P.OK().Invoke();
                    Error('CEM handler error');
                end;
            5:
                begin
                    asserterror P.OK().Invoke();
                    Cfg.Add('caught ' + GetLastErrorText());
                end;
            6:
                PressCard(P);
            7:
                Error('CEM handler error');
            8:
                P.Cancel().Invoke();
            9:
                P.Close();
        end;
    end;

    local procedure PressCard(var P: TestPage "CEM Save Card")
    begin
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_NoError()
    begin
        Initialize();

        RunCard('none', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 0, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageError()
    begin
        Initialize();

        RunCard('m-error', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-error', 0, true, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-testfield', 0, true, '| Dialog | returned | M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-empty', 0, true, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-info', 0, true, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 0, false, '| Dialog | returned | M-card EDIT; Q-card OK; C-card; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageRefuses_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-false', 0, true, '| Dialog | returned | M-card EDIT; Q-card OK; C-card; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-write', 0, true, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageCommitsThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-commit', 0, true, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-confirm', 0, true, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-message', 0, true, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_PageCatches_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-catch', 0, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableError()
    begin
        Initialize();

        RunCard('t-error', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-error', 0, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-testfield', 0, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-empty', 0, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-write', 0, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-confirm', 0, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditReturns_TableMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-message', 0, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_NoError()
    begin
        Initialize();

        RunCard('none', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 1, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageError()
    begin
        Initialize();

        RunCard('m-error', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-error', 1, true, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 1, false, '| Dialog | returned | M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-testfield', 1, true, '| Dialog | returned | M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 1, false, '| Dialog | returned | M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-empty', 1, true, '| Dialog | returned | M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-info', 1, true, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 1, false, '| Dialog | returned | M-card EDIT; Q-card OK; C-card; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageRefuses_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-false', 1, true, '| Dialog | returned | M-card EDIT; Q-card OK; C-card; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-write', 1, true, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageCommitsThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-commit', 1, true, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-confirm', 1, true, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-message', 1, true, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_PageCatches_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-catch', 1, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableError()
    begin
        Initialize();

        RunCard('t-error', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-error', 1, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-testfield', 1, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-empty', 1, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-write', 1, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-confirm', 1, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOk_TableMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-message', 1, true, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_NoError()
    begin
        Initialize();

        RunCard('none', 2, false, '| TestPageNotOpened | The TestPage is not open. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageError()
    begin
        Initialize();

        RunCard('m-error', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 2, false, '| Dialog | returned | M-card EDIT; M-card EDIT; after OK EDIT; M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 2, false, '| Dialog | returned | M-card EDIT; M-card EDIT; after OK EDIT; M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 2, false, '| TestPageNotOpened | The TestPage is not open. | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 2, false, '| TestPageNotOpened | The TestPage is not open. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_TableError()
    begin
        Initialize();

        RunCard('t-error', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; after OK EDIT; M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; after OK EDIT; M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkReads_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_NoError()
    begin
        Initialize();

        RunCard('none', 3, false, '| TestPageNotOpened | The TestPage is not open. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; second OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageError()
    begin
        Initialize();

        RunCard('m-error', 3, false, '| Dialog | returned | M-card EDIT; second OK; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 3, false, '| Dialog | returned | M-card EDIT; M-card EDIT; second OK; M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 3, false, '| Dialog | returned | M-card EDIT; M-card EDIT; second OK; M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 3, false, '| Dialog | returned | M-card EDIT; second OK; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 3, false, '| TestPageNotOpened | The TestPage is not open. | M-card EDIT; Q-card OK; C-card; second OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 3, false, '| Dialog | returned | M-card EDIT; second OK; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 3, false, '| Dialog | returned | M-card EDIT; second OK; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 3, false, '| Dialog | returned | M-card EDIT; second OK; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 3, false, '| Dialog | returned | M-card EDIT; second OK; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 3, false, '| TestPageNotOpened | The TestPage is not open. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; second OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_TableError()
    begin
        Initialize();

        RunCard('t-error', 3, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; second OK; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 3, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; second OK; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 3, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; second OK; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 3, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; second OK; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 3, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; second OK; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkTwice_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 3, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; second OK; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_NoError()
    begin
        Initialize();

        RunCard('none', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 4, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageError()
    begin
        Initialize();

        RunCard('m-error', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-error', 4, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 4, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-testfield', 4, true, '| Dialog | CEM handler error | M-card EDIT; M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 4, false, '| Dialog |  | M-card EDIT; M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-empty', 4, true, '| Dialog | CEM handler error | M-card EDIT; M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-info', 4, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 4, false, '| Dialog | CEM handler error | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageRefuses_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-false', 4, true, '| Dialog | CEM handler error | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-write', 4, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageCommitsThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-commit', 4, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-confirm', 4, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-message', 4, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_PageCatches_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-catch', 4, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableError()
    begin
        Initialize();

        RunCard('t-error', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-error', 4, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 4, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-testfield', 4, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 4, false, '| Dialog |  | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-empty', 4, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-write', 4, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-confirm', 4, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkError_TableMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-message', 4, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_NoError()
    begin
        Initialize();

        RunCard('none', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageError()
    begin
        Initialize();

        RunCard('m-error', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 5, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 5, false, '| Dialog |  | M-card EDIT; M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_TableError()
    begin
        Initialize();

        RunCard('t-error', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 5, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 5, false, '| Dialog |  | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkCaught_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 5, false, '| AssertError | An error was expected inside an ASSERTERROR statement. | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_NoError()
    begin
        Initialize();

        RunCard('none', 6, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageError()
    begin
        Initialize();

        RunCard('m-error', 6, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 6, false, '| Dialog | returned | M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 6, false, '| Dialog | returned | M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 6, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 6, false, '| Dialog | returned | M-card EDIT; Q-card OK; C-card; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 6, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 6, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 6, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 6, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 6, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_TableError()
    begin
        Initialize();

        RunCard('t-error', 6, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 6, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 6, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 6, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 6, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditOkInProcedure_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 6, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_NoError()
    begin
        Initialize();

        RunCard('none', 7, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_NoError_ViaCodeunit()
    begin
        Initialize();

        RunCard('none', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageError()
    begin
        Initialize();

        RunCard('m-error', 7, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-error', 7, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 7, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-testfield', 7, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 7, false, '| Dialog |  | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-empty', 7, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 7, false, '| Dialog | CEM save info | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageErrorInfo_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-info', 7, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 7, false, '| Dialog | CEM handler error | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageRefuses_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-false', 7, true, '| Dialog | CEM handler error | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 7, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-write', 7, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 7, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageCommitsThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-commit', 7, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 7, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-confirm', 7, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-message', 7, true, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 7, false, '| Dialog | CEM caught in the save | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_PageCatches_ViaCodeunit()
    begin
        Initialize();

        RunCard('m-catch', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableError()
    begin
        Initialize();

        RunCard('t-error', 7, false, '| Dialog | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-error', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 7, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableTestField_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-testfield', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 7, false, '| Dialog |  | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableEmptyError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-empty', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 7, false, '| Dialog | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableWritesThenError_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-write', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 7, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-confirm', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_TableMessage_ViaCodeunit()
    begin
        Initialize();

        RunCard('t-message', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_QueryError()
    begin
        Initialize();

        RunCard('q-error', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-error', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_QueryRefuses()
    begin
        Initialize();

        RunCard('q-false', 7, false, '| FormCloseNotAllowed | The page cannot be closed at this time. | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_QueryRefuses_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-false', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_CloseError()
    begin
        Initialize();

        RunCard('c-error', 7, false, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-error', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_CloseConfirm()
    begin
        Initialize();

        RunCard('c-confirm', 7, false, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditError_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-confirm', 7, true, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_NoError()
    begin
        Initialize();

        RunCard('none', 8, false, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageError()
    begin
        Initialize();

        RunCard('m-error', 8, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 8, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 8, false, '| Dialog |  | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 8, false, '| Dialog | CEM save info | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 8, false, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 8, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 8, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 8, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 8, false, '| Dialog | CEM caught in the save | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_TableError()
    begin
        Initialize();

        RunCard('t-error', 8, false, '| Dialog | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 8, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 8, false, '| Dialog |  | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 8, false, '| Dialog | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 8, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_QueryError()
    begin
        Initialize();

        RunCard('q-error', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_QueryError_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-error', 8, true, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_QueryRefuses()
    begin
        Initialize();

        RunCard('q-false', 8, false, '| FormCloseNotAllowed | The page cannot be closed at this time. | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_QueryRefuses_ViaCodeunit()
    begin
        Initialize();

        RunCard('q-false', 8, true, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_CloseError()
    begin
        Initialize();

        RunCard('c-error', 8, false, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_CloseError_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-error', 8, true, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_CloseConfirm()
    begin
        Initialize();

        RunCard('c-confirm', 8, false, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditCancel_CloseConfirm_ViaCodeunit()
    begin
        Initialize();

        RunCard('c-confirm', 8, true, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_NoError()
    begin
        Initialize();

        RunCard('none', 9, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageError()
    begin
        Initialize();

        RunCard('m-error', 9, false, '| TestWrapped | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 9, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 9, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 9, false, '| TestWrapped | CEM save info | M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 9, false, '| Dialog | returned | M-card EDIT; Q-card OK; C-card; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 9, false, '| TestWrapped | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 9, false, '| TestWrapped | CEM save error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 9, false, '| TestWrapped | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 9, false, '| TestWrapped | Unhandled UI: Message CEM save message | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 9, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_TableError()
    begin
        Initialize();

        RunCard('t-error', 9, false, '| TestWrapped | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 9, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 9, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 9, false, '| TestWrapped | CEM save error | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 9, false, '| TestWrapped | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_EditClose_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 9, false, '| TestWrapped | Unhandled UI: Message CEM save message | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_NoError()
    begin
        Initialize();

        RunCard('none', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-card ; T-ins ; M-card NEW; T-mod NEW; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageError()
    begin
        Initialize();

        RunCard('m-error', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 10, false, '| Dialog | returned | I-card ; I-card NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 10, false, '| Dialog | returned | I-card ; I-card NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save info'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-card ; M-card NEW; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 10, false, '| Dialog | CEM caught in the save | I-card ; T-ins ; M-card NEW; T-mod NEW; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_TableError()
    begin
        Initialize();

        RunCard('t-error', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 10, false, '| Dialog | returned | I-card ; T-ins ; I-card NEW; T-ins NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 10, false, '| Dialog | returned | I-card ; T-ins ; I-card NEW; T-ins NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewReturns_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_NoError()
    begin
        Initialize();

        RunCard('none', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-card ; T-ins ; M-card NEW; T-mod NEW; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageError()
    begin
        Initialize();

        RunCard('m-error', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageTestField()
    begin
        Initialize();

        RunCard('m-testfield', 11, false, '| Dialog | returned | I-card ; I-card NEW; I-card NEW; I-card NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageEmptyError()
    begin
        Initialize();

        RunCard('m-empty', 11, false, '| Dialog | returned | I-card ; I-card NEW; I-card NEW; I-card NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageErrorInfo()
    begin
        Initialize();

        RunCard('m-info', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save info'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageRefuses()
    begin
        Initialize();

        RunCard('m-false', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-card ; M-card NEW; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageWritesThenError()
    begin
        Initialize();

        RunCard('m-write', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageCommitsThenError()
    begin
        Initialize();

        RunCard('m-commit', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageConfirm()
    begin
        Initialize();

        RunCard('m-confirm', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageMessage()
    begin
        Initialize();

        RunCard('m-message', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_PageCatches()
    begin
        Initialize();

        RunCard('m-catch', 11, false, '| Dialog | CEM caught in the save | I-card ; T-ins ; M-card NEW; T-mod NEW; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_TableError()
    begin
        Initialize();

        RunCard('t-error', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_TableTestField()
    begin
        Initialize();

        RunCard('t-testfield', 11, false, '| Dialog | returned | I-card ; T-ins ; I-card NEW; T-ins NEW; I-card NEW; T-ins NEW; I-card NEW; T-ins NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_TableEmptyError()
    begin
        Initialize();

        RunCard('t-empty', 11, false, '| Dialog | returned | I-card ; T-ins ; I-card NEW; T-ins NEW; I-card NEW; T-ins NEW; I-card NEW; T-ins NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_TableWritesThenError()
    begin
        Initialize();

        RunCard('t-write', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_TableConfirm()
    begin
        Initialize();

        RunCard('t-confirm', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardRun_NewOk_TableMessage()
    begin
        Initialize();

        RunCard('t-message', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;
}

codeunit 88245 "CEM Save Fails Other Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Saves: Codeunit "CEM Save";

    local procedure Initialize()
    var
        Row: Record "CEM Save Row";
    begin
        Help.Setup('none', '', 0);
        Saves.Set('none', 0);
        Row.DeleteAll();
        Row."Code" := 'R1';
        Row.Name := 'start';
        Row.Insert();
        Commit();
        Cfg.Take();
    end;

    // The error code | the error text | the triggers, what the handler read, the return with the rows then | the rows after the error took
    // back what was not committed.
    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(
            Expected, '| ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Saves.Rows(),
            'the last error, the triggers and the rows');
    end;

    local procedure RunCardVar(Source: Text; Mode: Integer; InCodeunit: Boolean; Expected: Text)
    var
        Row: Record "CEM Save Row";
        PageVar: Page "CEM Save Card";
    begin
        Saves.Set(Source, Mode);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        ClearLastError();
        asserterror begin
            if InCodeunit then
                Saves.RunCardVar(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Cfg.Add('returned, last error <' + GetLastErrorCode() + '|' + GetLastErrorText() + '>');
            Cfg.Add(Saves.Rows());
            Error('returned');
        end;
        Check(Expected);
    end;

    local procedure RunList(Source: Text; Mode: Integer; InCodeunit: Boolean; Expected: Text)
    var
        Row: Record "CEM Save Row";
    begin
        Saves.Set(Source, Mode);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        ClearLastError();
        asserterror begin
            if InCodeunit then
                Saves.RunList(Row)
            else begin
                Page.Run(Page::"CEM Save List", Row);
            end;
            Cfg.Add('returned, last error <' + GetLastErrorCode() + '|' + GetLastErrorText() + '>');
            Cfg.Add(Saves.Rows());
            Error('returned');
        end;
        Check(Expected);
    end;

    local procedure RunWizard(Source: Text; Mode: Integer; InCodeunit: Boolean; Expected: Text)
    var
        Row: Record "CEM Save Row";
        PageVar: Page "CEM Save Wizard";
    begin
        Saves.Set(Source, Mode);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        ClearLastError();
        asserterror begin
            if InCodeunit then
                Saves.RunWizard(Row)
            else begin
                PageVar.SetRecord(Row);
                PageVar.Run();
            end;
            Cfg.Add('returned, last error <' + GetLastErrorCode() + '|' + GetLastErrorText() + '>');
            Cfg.Add(Saves.Rows());
            Error('returned');
        end;
        Check(Expected);
    end;

    [PageHandler]
    procedure CardSaves(var P: TestPage "CEM Save Card")
    begin
        if Saves.Mode() >= 10 then begin
            P.New();
            P."Code".SetValue('N1');
            P.Name.SetValue('NEW');
        end else
            P.Name.SetValue('EDIT');
        case Saves.Mode() of
            1, 11:
                P.OK().Invoke();
            2:
                begin
                    P.OK().Invoke();
                    Cfg.Add('after OK ' + P.Name.Value());
                end;
            3:
                begin
                    P.OK().Invoke();
                    Cfg.Add('second OK');
                    P.OK().Invoke();
                end;
            4:
                begin
                    P.OK().Invoke();
                    Error('CEM handler error');
                end;
            5:
                begin
                    asserterror P.OK().Invoke();
                    Cfg.Add('caught ' + GetLastErrorText());
                end;
            6:
                PressCardVar(P);
            7:
                Error('CEM handler error');
            8:
                P.Cancel().Invoke();
            9:
                P.Close();
        end;
    end;

    local procedure PressCardVar(var P: TestPage "CEM Save Card")
    begin
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure ListSaves(var P: TestPage "CEM Save List")
    begin
        if Saves.Mode() >= 10 then begin
            P.New();
            P."Code".SetValue('N1');
            P.Name.SetValue('NEW');
        end else
            P.Name.SetValue('EDIT');
        case Saves.Mode() of
            1, 11:
                P.OK().Invoke();
            2:
                begin
                    P.OK().Invoke();
                    Cfg.Add('after OK ' + P.Name.Value());
                end;
            3:
                begin
                    P.OK().Invoke();
                    Cfg.Add('second OK');
                    P.OK().Invoke();
                end;
            4:
                begin
                    P.OK().Invoke();
                    Error('CEM handler error');
                end;
            5:
                begin
                    asserterror P.OK().Invoke();
                    Cfg.Add('caught ' + GetLastErrorText());
                end;
            6:
                PressList(P);
            7:
                Error('CEM handler error');
            8:
                P.Cancel().Invoke();
            9:
                P.Close();
        end;
    end;

    local procedure PressList(var P: TestPage "CEM Save List")
    begin
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure WizardSaves(var P: TestPage "CEM Save Wizard")
    begin
        if Saves.Mode() >= 10 then begin
            P.New();
            P.Name.SetValue('NEW');
        end else
            P.Name.SetValue('EDIT');
        case Saves.Mode() of
            1, 11:
                P.OK().Invoke();
            2:
                begin
                    P.OK().Invoke();
                    Cfg.Add('after OK ' + P.Name.Value());
                end;
            3:
                begin
                    P.OK().Invoke();
                    Cfg.Add('second OK');
                    P.OK().Invoke();
                end;
            4:
                begin
                    P.OK().Invoke();
                    Error('CEM handler error');
                end;
            5:
                begin
                    asserterror P.OK().Invoke();
                    Cfg.Add('caught ' + GetLastErrorText());
                end;
            6:
                PressWizard(P);
            7:
                Error('CEM handler error');
            8:
                P.Cancel().Invoke();
            9:
                P.Close();
        end;
    end;

    local procedure PressWizard(var P: TestPage "CEM Save Wizard")
    begin
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_NoError()
    begin
        Initialize();

        RunCardVar('none', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageError()
    begin
        Initialize();

        RunCardVar('m-error', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageTestField()
    begin
        Initialize();

        RunCardVar('m-testfield', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageEmptyError()
    begin
        Initialize();

        RunCardVar('m-empty', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageErrorInfo()
    begin
        Initialize();

        RunCardVar('m-info', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageRefuses()
    begin
        Initialize();

        RunCardVar('m-false', 0, false, '| Dialog | returned | M-card EDIT; Q-card OK; C-card; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageWritesThenError()
    begin
        Initialize();

        RunCardVar('m-write', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageCommitsThenError()
    begin
        Initialize();

        RunCardVar('m-commit', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageConfirm()
    begin
        Initialize();

        RunCardVar('m-confirm', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageMessage()
    begin
        Initialize();

        RunCardVar('m-message', 0, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_PageCatches()
    begin
        Initialize();

        RunCardVar('m-catch', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_TableError()
    begin
        Initialize();

        RunCardVar('t-error', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_TableTestField()
    begin
        Initialize();

        RunCardVar('t-testfield', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_TableEmptyError()
    begin
        Initialize();

        RunCardVar('t-empty', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_TableWritesThenError()
    begin
        Initialize();

        RunCardVar('t-write', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_TableConfirm()
    begin
        Initialize();

        RunCardVar('t-confirm', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditReturns_TableMessage()
    begin
        Initialize();

        RunCardVar('t-message', 0, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_NoError()
    begin
        Initialize();

        RunCardVar('none', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageError()
    begin
        Initialize();

        RunCardVar('m-error', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageTestField()
    begin
        Initialize();

        RunCardVar('m-testfield', 1, false, '| Dialog | returned | M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageEmptyError()
    begin
        Initialize();

        RunCardVar('m-empty', 1, false, '| Dialog | returned | M-card EDIT; M-card EDIT; M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageErrorInfo()
    begin
        Initialize();

        RunCardVar('m-info', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageRefuses()
    begin
        Initialize();

        RunCardVar('m-false', 1, false, '| Dialog | returned | M-card EDIT; Q-card OK; C-card; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageWritesThenError()
    begin
        Initialize();

        RunCardVar('m-write', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageCommitsThenError()
    begin
        Initialize();

        RunCardVar('m-commit', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageConfirm()
    begin
        Initialize();

        RunCardVar('m-confirm', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageMessage()
    begin
        Initialize();

        RunCardVar('m-message', 1, false, '| Dialog | returned | M-card EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_PageCatches()
    begin
        Initialize();

        RunCardVar('m-catch', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_TableError()
    begin
        Initialize();

        RunCardVar('t-error', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_TableTestField()
    begin
        Initialize();

        RunCardVar('t-testfield', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_TableEmptyError()
    begin
        Initialize();

        RunCardVar('t-empty', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_TableWritesThenError()
    begin
        Initialize();

        RunCardVar('t-write', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_TableConfirm()
    begin
        Initialize();

        RunCardVar('t-confirm', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOk_TableMessage()
    begin
        Initialize();

        RunCardVar('t-message', 1, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_NoError()
    begin
        Initialize();

        RunCardVar('none', 2, false, '| TestPageNotOpened | The TestPage is not open. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageError()
    begin
        Initialize();

        RunCardVar('m-error', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageTestField()
    begin
        Initialize();

        RunCardVar('m-testfield', 2, false, '| Dialog | returned | M-card EDIT; M-card EDIT; after OK EDIT; M-card EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageEmptyError()
    begin
        Initialize();

        RunCardVar('m-empty', 2, false, '| Dialog | returned | M-card EDIT; M-card EDIT; after OK EDIT; M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageErrorInfo()
    begin
        Initialize();

        RunCardVar('m-info', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageRefuses()
    begin
        Initialize();

        RunCardVar('m-false', 2, false, '| TestPageNotOpened | The TestPage is not open. | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageWritesThenError()
    begin
        Initialize();

        RunCardVar('m-write', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageCommitsThenError()
    begin
        Initialize();

        RunCardVar('m-commit', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageConfirm()
    begin
        Initialize();

        RunCardVar('m-confirm', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageMessage()
    begin
        Initialize();

        RunCardVar('m-message', 2, false, '| Dialog | returned | M-card EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_PageCatches()
    begin
        Initialize();

        RunCardVar('m-catch', 2, false, '| TestPageNotOpened | The TestPage is not open. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_TableError()
    begin
        Initialize();

        RunCardVar('t-error', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_TableTestField()
    begin
        Initialize();

        RunCardVar('t-testfield', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; after OK EDIT; M-card EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_TableEmptyError()
    begin
        Initialize();

        RunCardVar('t-empty', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; after OK EDIT; M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_TableWritesThenError()
    begin
        Initialize();

        RunCardVar('t-write', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_TableConfirm()
    begin
        Initialize();

        RunCardVar('t-confirm', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkReads_TableMessage()
    begin
        Initialize();

        RunCardVar('t-message', 2, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_NoError()
    begin
        Initialize();

        RunCardVar('none', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageError()
    begin
        Initialize();

        RunCardVar('m-error', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageTestField()
    begin
        Initialize();

        RunCardVar('m-testfield', 4, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageEmptyError()
    begin
        Initialize();

        RunCardVar('m-empty', 4, false, '| Dialog |  | M-card EDIT; M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageErrorInfo()
    begin
        Initialize();

        RunCardVar('m-info', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageRefuses()
    begin
        Initialize();

        RunCardVar('m-false', 4, false, '| Dialog | CEM handler error | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageWritesThenError()
    begin
        Initialize();

        RunCardVar('m-write', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageCommitsThenError()
    begin
        Initialize();

        RunCardVar('m-commit', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageConfirm()
    begin
        Initialize();

        RunCardVar('m-confirm', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageMessage()
    begin
        Initialize();

        RunCardVar('m-message', 4, false, '| Dialog | CEM handler error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_PageCatches()
    begin
        Initialize();

        RunCardVar('m-catch', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_TableError()
    begin
        Initialize();

        RunCardVar('t-error', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_TableTestField()
    begin
        Initialize();

        RunCardVar('t-testfield', 4, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_TableEmptyError()
    begin
        Initialize();

        RunCardVar('t-empty', 4, false, '| Dialog |  | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_TableWritesThenError()
    begin
        Initialize();

        RunCardVar('t-write', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_TableConfirm()
    begin
        Initialize();

        RunCardVar('t-confirm', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditOkError_TableMessage()
    begin
        Initialize();

        RunCardVar('t-message', 4, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_NoError()
    begin
        Initialize();

        RunCardVar('none', 7, false, '| Dialog | CEM handler error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageError()
    begin
        Initialize();

        RunCardVar('m-error', 7, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageTestField()
    begin
        Initialize();

        RunCardVar('m-testfield', 7, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageEmptyError()
    begin
        Initialize();

        RunCardVar('m-empty', 7, false, '| Dialog |  | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageErrorInfo()
    begin
        Initialize();

        RunCardVar('m-info', 7, false, '| Dialog | CEM save info | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageRefuses()
    begin
        Initialize();

        RunCardVar('m-false', 7, false, '| Dialog | CEM handler error | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageWritesThenError()
    begin
        Initialize();

        RunCardVar('m-write', 7, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageCommitsThenError()
    begin
        Initialize();

        RunCardVar('m-commit', 7, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageConfirm()
    begin
        Initialize();

        RunCardVar('m-confirm', 7, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageMessage()
    begin
        Initialize();

        RunCardVar('m-message', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_PageCatches()
    begin
        Initialize();

        RunCardVar('m-catch', 7, false, '| Dialog | CEM caught in the save | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_TableError()
    begin
        Initialize();

        RunCardVar('t-error', 7, false, '| Dialog | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_TableTestField()
    begin
        Initialize();

        RunCardVar('t-testfield', 7, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_TableEmptyError()
    begin
        Initialize();

        RunCardVar('t-empty', 7, false, '| Dialog |  | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_TableWritesThenError()
    begin
        Initialize();

        RunCardVar('t-write', 7, false, '| Dialog | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_TableConfirm()
    begin
        Initialize();

        RunCardVar('t-confirm', 7, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_TableMessage()
    begin
        Initialize();

        RunCardVar('t-message', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_QueryError()
    begin
        Initialize();

        RunCardVar('q-error', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_QueryRefuses()
    begin
        Initialize();

        RunCardVar('q-false', 7, false, '| FormCloseNotAllowed | The page cannot be closed at this time. | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_CloseError()
    begin
        Initialize();

        RunCardVar('c-error', 7, false, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditError_CloseConfirm()
    begin
        Initialize();

        RunCardVar('c-confirm', 7, false, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_NoError()
    begin
        Initialize();

        RunCardVar('none', 8, false, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageError()
    begin
        Initialize();

        RunCardVar('m-error', 8, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageTestField()
    begin
        Initialize();

        RunCardVar('m-testfield', 8, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageEmptyError()
    begin
        Initialize();

        RunCardVar('m-empty', 8, false, '| Dialog |  | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageErrorInfo()
    begin
        Initialize();

        RunCardVar('m-info', 8, false, '| Dialog | CEM save info | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageRefuses()
    begin
        Initialize();

        RunCardVar('m-false', 8, false, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-card EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageWritesThenError()
    begin
        Initialize();

        RunCardVar('m-write', 8, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageCommitsThenError()
    begin
        Initialize();

        RunCardVar('m-commit', 8, false, '| Dialog | CEM save error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageConfirm()
    begin
        Initialize();

        RunCardVar('m-confirm', 8, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageMessage()
    begin
        Initialize();

        RunCardVar('m-message', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_PageCatches()
    begin
        Initialize();

        RunCardVar('m-catch', 8, false, '| Dialog | CEM caught in the save | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_TableError()
    begin
        Initialize();

        RunCardVar('t-error', 8, false, '| Dialog | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_TableTestField()
    begin
        Initialize();

        RunCardVar('t-testfield', 8, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_TableEmptyError()
    begin
        Initialize();

        RunCardVar('t-empty', 8, false, '| Dialog |  | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_TableWritesThenError()
    begin
        Initialize();

        RunCardVar('t-write', 8, false, '| Dialog | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_TableConfirm()
    begin
        Initialize();

        RunCardVar('t-confirm', 8, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_TableMessage()
    begin
        Initialize();

        RunCardVar('t-message', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_QueryError()
    begin
        Initialize();

        RunCardVar('q-error', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_QueryRefuses()
    begin
        Initialize();

        RunCardVar('q-false', 8, false, '| FormCloseNotAllowed | The page cannot be closed at this time. | M-card EDIT; T-mod EDIT; Q-card OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_CloseError()
    begin
        Initialize();

        RunCardVar('c-error', 8, false, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditCancel_CloseConfirm()
    begin
        Initialize();

        RunCardVar('c-confirm', 8, false, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-card EDIT; T-mod EDIT; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_NoError()
    begin
        Initialize();

        RunCardVar('none', 9, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageError()
    begin
        Initialize();

        RunCardVar('m-error', 9, false, '| TestWrapped | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageTestField()
    begin
        Initialize();

        RunCardVar('m-testfield', 9, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageEmptyError()
    begin
        Initialize();

        RunCardVar('m-empty', 9, false, '| Dialog | returned | M-card EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageErrorInfo()
    begin
        Initialize();

        RunCardVar('m-info', 9, false, '| TestWrapped | CEM save info | M-card EDIT; M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageRefuses()
    begin
        Initialize();

        RunCardVar('m-false', 9, false, '| Dialog | returned | M-card EDIT; Q-card OK; C-card; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageWritesThenError()
    begin
        Initialize();

        RunCardVar('m-write', 9, false, '| TestWrapped | CEM save error | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageCommitsThenError()
    begin
        Initialize();

        RunCardVar('m-commit', 9, false, '| TestWrapped | CEM save error | M-card EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageConfirm()
    begin
        Initialize();

        RunCardVar('m-confirm', 9, false, '| TestWrapped | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageMessage()
    begin
        Initialize();

        RunCardVar('m-message', 9, false, '| TestWrapped | Unhandled UI: Message CEM save message | M-card EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_PageCatches()
    begin
        Initialize();

        RunCardVar('m-catch', 9, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_TableError()
    begin
        Initialize();

        RunCardVar('t-error', 9, false, '| TestWrapped | CEM save error | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_TableTestField()
    begin
        Initialize();

        RunCardVar('t-testfield', 9, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_TableEmptyError()
    begin
        Initialize();

        RunCardVar('t-empty', 9, false, '| Dialog | returned | M-card EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_TableWritesThenError()
    begin
        Initialize();

        RunCardVar('t-write', 9, false, '| TestWrapped | CEM save error | M-card EDIT; T-mod EDIT; M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_TableConfirm()
    begin
        Initialize();

        RunCardVar('t-confirm', 9, false, '| TestWrapped | Unhandled UI: Confirm CEM save confirm? | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_EditClose_TableMessage()
    begin
        Initialize();

        RunCardVar('t-message', 9, false, '| TestWrapped | Unhandled UI: Message CEM save message | M-card EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_NoError()
    begin
        Initialize();

        RunCardVar('none', 10, false, '| Dialog | returned | I-card ; T-ins ; M-card NEW; T-mod NEW; Q-card OK; C-card; returned, last error <|>; N1=NEW R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageError()
    begin
        Initialize();

        RunCardVar('m-error', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageTestField()
    begin
        Initialize();

        RunCardVar('m-testfield', 10, false, '| Dialog | returned | I-card ; I-card NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageEmptyError()
    begin
        Initialize();

        RunCardVar('m-empty', 10, false, '| Dialog | returned | I-card ; I-card NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageErrorInfo()
    begin
        Initialize();

        RunCardVar('m-info', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save info'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageRefuses()
    begin
        Initialize();

        RunCardVar('m-false', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-card ; M-card NEW; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageWritesThenError()
    begin
        Initialize();

        RunCardVar('m-write', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageCommitsThenError()
    begin
        Initialize();

        RunCardVar('m-commit', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageConfirm()
    begin
        Initialize();

        RunCardVar('m-confirm', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageMessage()
    begin
        Initialize();

        RunCardVar('m-message', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_PageCatches()
    begin
        Initialize();

        RunCardVar('m-catch', 10, false, '| Dialog | returned | I-card ; T-ins ; M-card NEW; T-mod NEW; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; N1=NEW R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_TableError()
    begin
        Initialize();

        RunCardVar('t-error', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_TableTestField()
    begin
        Initialize();

        RunCardVar('t-testfield', 10, false, '| Dialog | returned | I-card ; T-ins ; I-card NEW; T-ins NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_TableEmptyError()
    begin
        Initialize();

        RunCardVar('t-empty', 10, false, '| Dialog | returned | I-card ; T-ins ; I-card NEW; T-ins NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_TableWritesThenError()
    begin
        Initialize();

        RunCardVar('t-write', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_TableConfirm()
    begin
        Initialize();

        RunCardVar('t-confirm', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewReturns_TableMessage()
    begin
        Initialize();

        RunCardVar('t-message', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_NoError()
    begin
        Initialize();

        RunCardVar('none', 11, false, '| Dialog | returned | I-card ; T-ins ; M-card NEW; T-mod NEW; Q-card OK; C-card; returned, last error <|>; N1=NEW R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageError()
    begin
        Initialize();

        RunCardVar('m-error', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageTestField()
    begin
        Initialize();

        RunCardVar('m-testfield', 11, false, '| Dialog | returned | I-card ; I-card NEW; I-card NEW; I-card NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageEmptyError()
    begin
        Initialize();

        RunCardVar('m-empty', 11, false, '| Dialog | returned | I-card ; I-card NEW; I-card NEW; I-card NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageErrorInfo()
    begin
        Initialize();

        RunCardVar('m-info', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save info'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageRefuses()
    begin
        Initialize();

        RunCardVar('m-false', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-card ; M-card NEW; Q-card OK; C-card; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageWritesThenError()
    begin
        Initialize();

        RunCardVar('m-write', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageCommitsThenError()
    begin
        Initialize();

        RunCardVar('m-commit', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageConfirm()
    begin
        Initialize();

        RunCardVar('m-confirm', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageMessage()
    begin
        Initialize();

        RunCardVar('m-message', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-card ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_PageCatches()
    begin
        Initialize();

        RunCardVar('m-catch', 11, false, '| Dialog | returned | I-card ; T-ins ; M-card NEW; T-mod NEW; Q-card OK; C-card; returned, last error <Dialog|CEM caught in the save>; N1=NEW R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_TableError()
    begin
        Initialize();

        RunCardVar('t-error', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_TableTestField()
    begin
        Initialize();

        RunCardVar('t-testfield', 11, false, '| Dialog | returned | I-card ; T-ins ; I-card NEW; T-ins NEW; I-card NEW; T-ins NEW; I-card NEW; T-ins NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_TableEmptyError()
    begin
        Initialize();

        RunCardVar('t-empty', 11, false, '| Dialog | returned | I-card ; T-ins ; I-card NEW; T-ins NEW; I-card NEW; T-ins NEW; I-card NEW; T-ins NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_TableWritesThenError()
    begin
        Initialize();

        RunCardVar('t-write', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_TableConfirm()
    begin
        Initialize();

        RunCardVar('t-confirm', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('CardSaves')]
    procedure CardVarRun_NewOk_TableMessage()
    begin
        Initialize();

        RunCardVar('t-message', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-card ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_NoError()
    begin
        Initialize();

        RunList('none', 0, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; Q-list OK; C-list; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageError()
    begin
        Initialize();

        RunList('m-error', 0, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageTestField()
    begin
        Initialize();

        RunList('m-testfield', 0, false, '| Dialog | returned | M-list EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageEmptyError()
    begin
        Initialize();

        RunList('m-empty', 0, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageErrorInfo()
    begin
        Initialize();

        RunList('m-info', 0, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageRefuses()
    begin
        Initialize();

        RunList('m-false', 0, false, '| Dialog | returned | M-list EDIT; Q-list OK; C-list; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageWritesThenError()
    begin
        Initialize();

        RunList('m-write', 0, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageCommitsThenError()
    begin
        Initialize();

        RunList('m-commit', 0, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageConfirm()
    begin
        Initialize();

        RunList('m-confirm', 0, false, '| Dialog | returned | M-list EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageMessage()
    begin
        Initialize();

        RunList('m-message', 0, false, '| Dialog | returned | M-list EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_PageCatches()
    begin
        Initialize();

        RunList('m-catch', 0, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; Q-list OK; C-list; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_TableError()
    begin
        Initialize();

        RunList('t-error', 0, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_TableTestField()
    begin
        Initialize();

        RunList('t-testfield', 0, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_TableEmptyError()
    begin
        Initialize();

        RunList('t-empty', 0, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_TableWritesThenError()
    begin
        Initialize();

        RunList('t-write', 0, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_TableConfirm()
    begin
        Initialize();

        RunList('t-confirm', 0, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditReturns_TableMessage()
    begin
        Initialize();

        RunList('t-message', 0, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_NoError()
    begin
        Initialize();

        RunList('none', 1, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; Q-list OK; C-list; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageError()
    begin
        Initialize();

        RunList('m-error', 1, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageTestField()
    begin
        Initialize();

        RunList('m-testfield', 1, false, '| Dialog | returned | M-list EDIT; M-list EDIT; M-list EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageEmptyError()
    begin
        Initialize();

        RunList('m-empty', 1, false, '| Dialog | returned | M-list EDIT; M-list EDIT; M-list EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageErrorInfo()
    begin
        Initialize();

        RunList('m-info', 1, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageRefuses()
    begin
        Initialize();

        RunList('m-false', 1, false, '| Dialog | returned | M-list EDIT; Q-list OK; C-list; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageWritesThenError()
    begin
        Initialize();

        RunList('m-write', 1, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageCommitsThenError()
    begin
        Initialize();

        RunList('m-commit', 1, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageConfirm()
    begin
        Initialize();

        RunList('m-confirm', 1, false, '| Dialog | returned | M-list EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageMessage()
    begin
        Initialize();

        RunList('m-message', 1, false, '| Dialog | returned | M-list EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_PageCatches()
    begin
        Initialize();

        RunList('m-catch', 1, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; Q-list OK; C-list; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_TableError()
    begin
        Initialize();

        RunList('t-error', 1, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_TableTestField()
    begin
        Initialize();

        RunList('t-testfield', 1, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_TableEmptyError()
    begin
        Initialize();

        RunList('t-empty', 1, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_TableWritesThenError()
    begin
        Initialize();

        RunList('t-write', 1, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_TableConfirm()
    begin
        Initialize();

        RunList('t-confirm', 1, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOk_TableMessage()
    begin
        Initialize();

        RunList('t-message', 1, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_NoError()
    begin
        Initialize();

        RunList('none', 2, false, '| TestPageNotOpened | The TestPage is not open. | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageError()
    begin
        Initialize();

        RunList('m-error', 2, false, '| Dialog | returned | M-list EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageTestField()
    begin
        Initialize();

        RunList('m-testfield', 2, false, '| Dialog | returned | M-list EDIT; M-list EDIT; after OK EDIT; M-list EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageEmptyError()
    begin
        Initialize();

        RunList('m-empty', 2, false, '| Dialog | returned | M-list EDIT; M-list EDIT; after OK EDIT; M-list EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageErrorInfo()
    begin
        Initialize();

        RunList('m-info', 2, false, '| Dialog | returned | M-list EDIT; after OK EDIT; returned, last error <Dialog|CEM save info>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageRefuses()
    begin
        Initialize();

        RunList('m-false', 2, false, '| TestPageNotOpened | The TestPage is not open. | M-list EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageWritesThenError()
    begin
        Initialize();

        RunList('m-write', 2, false, '| Dialog | returned | M-list EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageCommitsThenError()
    begin
        Initialize();

        RunList('m-commit', 2, false, '| Dialog | returned | M-list EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageConfirm()
    begin
        Initialize();

        RunList('m-confirm', 2, false, '| Dialog | returned | M-list EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageMessage()
    begin
        Initialize();

        RunList('m-message', 2, false, '| Dialog | returned | M-list EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_PageCatches()
    begin
        Initialize();

        RunList('m-catch', 2, false, '| TestPageNotOpened | The TestPage is not open. | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_TableError()
    begin
        Initialize();

        RunList('t-error', 2, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_TableTestField()
    begin
        Initialize();

        RunList('t-testfield', 2, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; after OK EDIT; M-list EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_TableEmptyError()
    begin
        Initialize();

        RunList('t-empty', 2, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; after OK EDIT; M-list EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_TableWritesThenError()
    begin
        Initialize();

        RunList('t-write', 2, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_TableConfirm()
    begin
        Initialize();

        RunList('t-confirm', 2, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkReads_TableMessage()
    begin
        Initialize();

        RunList('t-message', 2, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_NoError()
    begin
        Initialize();

        RunList('none', 4, false, '| Dialog | CEM handler error | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageError()
    begin
        Initialize();

        RunList('m-error', 4, false, '| Dialog | CEM handler error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageTestField()
    begin
        Initialize();

        RunList('m-testfield', 4, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-list EDIT; M-list EDIT; M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageEmptyError()
    begin
        Initialize();

        RunList('m-empty', 4, false, '| Dialog |  | M-list EDIT; M-list EDIT; M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageErrorInfo()
    begin
        Initialize();

        RunList('m-info', 4, false, '| Dialog | CEM handler error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageRefuses()
    begin
        Initialize();

        RunList('m-false', 4, false, '| Dialog | CEM handler error | M-list EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageWritesThenError()
    begin
        Initialize();

        RunList('m-write', 4, false, '| Dialog | CEM handler error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageCommitsThenError()
    begin
        Initialize();

        RunList('m-commit', 4, false, '| Dialog | CEM handler error | M-list EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageConfirm()
    begin
        Initialize();

        RunList('m-confirm', 4, false, '| Dialog | CEM handler error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageMessage()
    begin
        Initialize();

        RunList('m-message', 4, false, '| Dialog | CEM handler error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_PageCatches()
    begin
        Initialize();

        RunList('m-catch', 4, false, '| Dialog | CEM handler error | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_TableError()
    begin
        Initialize();

        RunList('t-error', 4, false, '| Dialog | CEM handler error | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_TableTestField()
    begin
        Initialize();

        RunList('t-testfield', 4, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_TableEmptyError()
    begin
        Initialize();

        RunList('t-empty', 4, false, '| Dialog |  | M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_TableWritesThenError()
    begin
        Initialize();

        RunList('t-write', 4, false, '| Dialog | CEM handler error | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_TableConfirm()
    begin
        Initialize();

        RunList('t-confirm', 4, false, '| Dialog | CEM handler error | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditOkError_TableMessage()
    begin
        Initialize();

        RunList('t-message', 4, false, '| Dialog | CEM handler error | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_NoError()
    begin
        Initialize();

        RunList('none', 7, false, '| Dialog | CEM handler error | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageError()
    begin
        Initialize();

        RunList('m-error', 7, false, '| Dialog | CEM save error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageTestField()
    begin
        Initialize();

        RunList('m-testfield', 7, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageEmptyError()
    begin
        Initialize();

        RunList('m-empty', 7, false, '| Dialog |  | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageErrorInfo()
    begin
        Initialize();

        RunList('m-info', 7, false, '| Dialog | CEM save info | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageRefuses()
    begin
        Initialize();

        RunList('m-false', 7, false, '| Dialog | CEM handler error | M-list EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageWritesThenError()
    begin
        Initialize();

        RunList('m-write', 7, false, '| Dialog | CEM save error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageCommitsThenError()
    begin
        Initialize();

        RunList('m-commit', 7, false, '| Dialog | CEM save error | M-list EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageConfirm()
    begin
        Initialize();

        RunList('m-confirm', 7, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageMessage()
    begin
        Initialize();

        RunList('m-message', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_PageCatches()
    begin
        Initialize();

        RunList('m-catch', 7, false, '| Dialog | CEM caught in the save | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_TableError()
    begin
        Initialize();

        RunList('t-error', 7, false, '| Dialog | CEM save error | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_TableTestField()
    begin
        Initialize();

        RunList('t-testfield', 7, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_TableEmptyError()
    begin
        Initialize();

        RunList('t-empty', 7, false, '| Dialog |  | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_TableWritesThenError()
    begin
        Initialize();

        RunList('t-write', 7, false, '| Dialog | CEM save error | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_TableConfirm()
    begin
        Initialize();

        RunList('t-confirm', 7, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_TableMessage()
    begin
        Initialize();

        RunList('t-message', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_QueryError()
    begin
        Initialize();

        RunList('q-error', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM query close error | M-list EDIT; T-mod EDIT; Q-list OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_QueryRefuses()
    begin
        Initialize();

        RunList('q-false', 7, false, '| FormCloseNotAllowed | The page cannot be closed at this time. | M-list EDIT; T-mod EDIT; Q-list OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_CloseError()
    begin
        Initialize();

        RunList('c-error', 7, false, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditError_CloseConfirm()
    begin
        Initialize();

        RunList('c-confirm', 7, false, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_NoError()
    begin
        Initialize();

        RunList('none', 8, false, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageError()
    begin
        Initialize();

        RunList('m-error', 8, false, '| Dialog | CEM save error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageTestField()
    begin
        Initialize();

        RunList('m-testfield', 8, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageEmptyError()
    begin
        Initialize();

        RunList('m-empty', 8, false, '| Dialog |  | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageErrorInfo()
    begin
        Initialize();

        RunList('m-info', 8, false, '| Dialog | CEM save info | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageRefuses()
    begin
        Initialize();

        RunList('m-false', 8, false, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | M-list EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageWritesThenError()
    begin
        Initialize();

        RunList('m-write', 8, false, '| Dialog | CEM save error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageCommitsThenError()
    begin
        Initialize();

        RunList('m-commit', 8, false, '| Dialog | CEM save error | M-list EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageConfirm()
    begin
        Initialize();

        RunList('m-confirm', 8, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageMessage()
    begin
        Initialize();

        RunList('m-message', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_PageCatches()
    begin
        Initialize();

        RunList('m-catch', 8, false, '| Dialog | CEM caught in the save | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_TableError()
    begin
        Initialize();

        RunList('t-error', 8, false, '| Dialog | CEM save error | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_TableTestField()
    begin
        Initialize();

        RunList('t-testfield', 8, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_TableEmptyError()
    begin
        Initialize();

        RunList('t-empty', 8, false, '| Dialog |  | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_TableWritesThenError()
    begin
        Initialize();

        RunList('t-write', 8, false, '| Dialog | CEM save error | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_TableConfirm()
    begin
        Initialize();

        RunList('t-confirm', 8, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_TableMessage()
    begin
        Initialize();

        RunList('t-message', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_QueryError()
    begin
        Initialize();

        RunList('q-error', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM query close error | M-list EDIT; T-mod EDIT; Q-list OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_QueryRefuses()
    begin
        Initialize();

        RunList('q-false', 8, false, '| FormCloseNotAllowed | The page cannot be closed at this time. | M-list EDIT; T-mod EDIT; Q-list OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_CloseError()
    begin
        Initialize();

        RunList('c-error', 8, false, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditCancel_CloseConfirm()
    begin
        Initialize();

        RunList('c-confirm', 8, false, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | M-list EDIT; T-mod EDIT; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_NoError()
    begin
        Initialize();

        RunList('none', 9, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; Q-list OK; C-list; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageError()
    begin
        Initialize();

        RunList('m-error', 9, false, '| TestWrapped | CEM save error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageTestField()
    begin
        Initialize();

        RunList('m-testfield', 9, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-list EDIT; M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageEmptyError()
    begin
        Initialize();

        RunList('m-empty', 9, false, '| Dialog | returned | M-list EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageErrorInfo()
    begin
        Initialize();

        RunList('m-info', 9, false, '| TestWrapped | CEM save info | M-list EDIT; M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageRefuses()
    begin
        Initialize();

        RunList('m-false', 9, false, '| Dialog | returned | M-list EDIT; Q-list OK; C-list; returned, last error <|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageWritesThenError()
    begin
        Initialize();

        RunList('m-write', 9, false, '| TestWrapped | CEM save error | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageCommitsThenError()
    begin
        Initialize();

        RunList('m-commit', 9, false, '| TestWrapped | CEM save error | M-list EDIT; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageConfirm()
    begin
        Initialize();

        RunList('m-confirm', 9, false, '| TestWrapped | Unhandled UI: Confirm CEM save confirm? | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageMessage()
    begin
        Initialize();

        RunList('m-message', 9, false, '| TestWrapped | Unhandled UI: Message CEM save message | M-list EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_PageCatches()
    begin
        Initialize();

        RunList('m-catch', 9, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; Q-list OK; C-list; returned, last error <Dialog|CEM caught in the save>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_TableError()
    begin
        Initialize();

        RunList('t-error', 9, false, '| TestWrapped | CEM save error | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_TableTestField()
    begin
        Initialize();

        RunList('t-testfield', 9, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_TableEmptyError()
    begin
        Initialize();

        RunList('t-empty', 9, false, '| Dialog | returned | M-list EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_TableWritesThenError()
    begin
        Initialize();

        RunList('t-write', 9, false, '| TestWrapped | CEM save error | M-list EDIT; T-mod EDIT; M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_TableConfirm()
    begin
        Initialize();

        RunList('t-confirm', 9, false, '| TestWrapped | Unhandled UI: Confirm CEM save confirm? | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_EditClose_TableMessage()
    begin
        Initialize();

        RunList('t-message', 9, false, '| TestWrapped | Unhandled UI: Message CEM save message | M-list EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_NoError()
    begin
        Initialize();

        RunList('none', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-list ; T-ins ; M-list NEW; T-mod NEW; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageError()
    begin
        Initialize();

        RunList('m-error', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageTestField()
    begin
        Initialize();

        RunList('m-testfield', 10, false, '| Dialog | returned | I-list ; I-list NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageEmptyError()
    begin
        Initialize();

        RunList('m-empty', 10, false, '| Dialog | returned | I-list ; I-list NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageErrorInfo()
    begin
        Initialize();

        RunList('m-info', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save info'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageRefuses()
    begin
        Initialize();

        RunList('m-false', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-list ; M-list NEW; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageWritesThenError()
    begin
        Initialize();

        RunList('m-write', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageCommitsThenError()
    begin
        Initialize();

        RunList('m-commit', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageConfirm()
    begin
        Initialize();

        RunList('m-confirm', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageMessage()
    begin
        Initialize();

        RunList('m-message', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_PageCatches()
    begin
        Initialize();

        RunList('m-catch', 10, false, '| Dialog | CEM caught in the save | I-list ; T-ins ; M-list NEW; T-mod NEW; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_TableError()
    begin
        Initialize();

        RunList('t-error', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_TableTestField()
    begin
        Initialize();

        RunList('t-testfield', 10, false, '| Dialog | returned | I-list ; T-ins ; I-list NEW; T-ins NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_TableEmptyError()
    begin
        Initialize();

        RunList('t-empty', 10, false, '| Dialog | returned | I-list ; T-ins ; I-list NEW; T-ins NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_TableWritesThenError()
    begin
        Initialize();

        RunList('t-write', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_TableConfirm()
    begin
        Initialize();

        RunList('t-confirm', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-list ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewReturns_TableMessage()
    begin
        Initialize();

        RunList('t-message', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-list ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_NoError()
    begin
        Initialize();

        RunList('none', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-list ; T-ins ; M-list NEW; T-mod NEW; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageError()
    begin
        Initialize();

        RunList('m-error', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageTestField()
    begin
        Initialize();

        RunList('m-testfield', 11, false, '| Dialog | returned | I-list ; I-list NEW; I-list NEW; I-list NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageEmptyError()
    begin
        Initialize();

        RunList('m-empty', 11, false, '| Dialog | returned | I-list ; I-list NEW; I-list NEW; I-list NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageErrorInfo()
    begin
        Initialize();

        RunList('m-info', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save info'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageRefuses()
    begin
        Initialize();

        RunList('m-false', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | I-list ; M-list NEW; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageWritesThenError()
    begin
        Initialize();

        RunList('m-write', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageCommitsThenError()
    begin
        Initialize();

        RunList('m-commit', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; | R1=start (3 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageConfirm()
    begin
        Initialize();

        RunList('m-confirm', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageMessage()
    begin
        Initialize();

        RunList('m-message', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-list ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_PageCatches()
    begin
        Initialize();

        RunList('m-catch', 11, false, '| Dialog | CEM caught in the save | I-list ; T-ins ; M-list NEW; T-mod NEW; Q-list OK; C-list; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_TableError()
    begin
        Initialize();

        RunList('t-error', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_TableTestField()
    begin
        Initialize();

        RunList('t-testfield', 11, false, '| Dialog | returned | I-list ; T-ins ; I-list NEW; T-ins NEW; I-list NEW; T-ins NEW; I-list NEW; T-ins NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_TableEmptyError()
    begin
        Initialize();

        RunList('t-empty', 11, false, '| Dialog | returned | I-list ; T-ins ; I-list NEW; T-ins NEW; I-list NEW; T-ins NEW; I-list NEW; T-ins NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_TableWritesThenError()
    begin
        Initialize();

        RunList('t-write', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | I-list ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_TableConfirm()
    begin
        Initialize();

        RunList('t-confirm', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | I-list ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('ListSaves')]
    procedure ListRun_NewOk_TableMessage()
    begin
        Initialize();

        RunList('t-message', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | I-list ; T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditReturns_NoError()
    begin
        Initialize();

        RunWizard('none', 0, false, '| Dialog | returned | T-mod EDIT; Q-wizard OK; C-wizard; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditReturns_TableError()
    begin
        Initialize();

        RunWizard('t-error', 0, false, '| Dialog | returned | T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditReturns_TableTestField()
    begin
        Initialize();

        RunWizard('t-testfield', 0, false, '| Dialog | returned | T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditReturns_TableEmptyError()
    begin
        Initialize();

        RunWizard('t-empty', 0, false, '| Dialog | returned | T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditReturns_TableWritesThenError()
    begin
        Initialize();

        RunWizard('t-write', 0, false, '| Dialog | returned | T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditReturns_TableConfirm()
    begin
        Initialize();

        RunWizard('t-confirm', 0, false, '| Dialog | returned | T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditReturns_TableMessage()
    begin
        Initialize();

        RunWizard('t-message', 0, false, '| Dialog | returned | T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOk_NoError()
    begin
        Initialize();

        RunWizard('none', 1, false, '| Dialog | returned | T-mod EDIT; Q-wizard OK; C-wizard; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOk_TableError()
    begin
        Initialize();

        RunWizard('t-error', 1, false, '| Dialog | returned | T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOk_TableTestField()
    begin
        Initialize();

        RunWizard('t-testfield', 1, false, '| Dialog | returned | T-mod EDIT; T-mod EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOk_TableEmptyError()
    begin
        Initialize();

        RunWizard('t-empty', 1, false, '| Dialog | returned | T-mod EDIT; T-mod EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOk_TableWritesThenError()
    begin
        Initialize();

        RunWizard('t-write', 1, false, '| Dialog | returned | T-mod EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOk_TableConfirm()
    begin
        Initialize();

        RunWizard('t-confirm', 1, false, '| Dialog | returned | T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOk_TableMessage()
    begin
        Initialize();

        RunWizard('t-message', 1, false, '| Dialog | returned | T-mod EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkReads_NoError()
    begin
        Initialize();

        RunWizard('none', 2, false, '| TestPageNotOpened | The TestPage is not open. | T-mod EDIT; Q-wizard OK; C-wizard; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkReads_TableError()
    begin
        Initialize();

        RunWizard('t-error', 2, false, '| Dialog | returned | T-mod EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkReads_TableTestField()
    begin
        Initialize();

        RunWizard('t-testfield', 2, false, '| Dialog | returned | T-mod EDIT; T-mod EDIT; after OK EDIT; T-mod EDIT; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkReads_TableEmptyError()
    begin
        Initialize();

        RunWizard('t-empty', 2, false, '| Dialog | returned | T-mod EDIT; T-mod EDIT; after OK EDIT; T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkReads_TableWritesThenError()
    begin
        Initialize();

        RunWizard('t-write', 2, false, '| Dialog | returned | T-mod EDIT; after OK EDIT; returned, last error <Dialog|CEM save error>; R1=start (3 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkReads_TableConfirm()
    begin
        Initialize();

        RunWizard('t-confirm', 2, false, '| Dialog | returned | T-mod EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Confirm CEM save confirm?>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkReads_TableMessage()
    begin
        Initialize();

        RunWizard('t-message', 2, false, '| Dialog | returned | T-mod EDIT; after OK EDIT; returned, last error <MissingUIHandler|Unhandled UI: Message CEM save message>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkError_NoError()
    begin
        Initialize();

        RunWizard('none', 4, false, '| Dialog | CEM handler error | T-mod EDIT; Q-wizard OK; C-wizard; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkError_TableError()
    begin
        Initialize();

        RunWizard('t-error', 4, false, '| Dialog | CEM handler error | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkError_TableTestField()
    begin
        Initialize();

        RunWizard('t-testfield', 4, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | T-mod EDIT; T-mod EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkError_TableEmptyError()
    begin
        Initialize();

        RunWizard('t-empty', 4, false, '| Dialog |  | T-mod EDIT; T-mod EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkError_TableWritesThenError()
    begin
        Initialize();

        RunWizard('t-write', 4, false, '| Dialog | CEM handler error | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkError_TableConfirm()
    begin
        Initialize();

        RunWizard('t-confirm', 4, false, '| Dialog | CEM handler error | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditOkError_TableMessage()
    begin
        Initialize();

        RunWizard('t-message', 4, false, '| Dialog | CEM handler error | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_NoError()
    begin
        Initialize();

        RunWizard('none', 7, false, '| Dialog | CEM handler error | T-mod EDIT; Q-wizard OK; C-wizard; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_TableError()
    begin
        Initialize();

        RunWizard('t-error', 7, false, '| Dialog | CEM save error | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_TableTestField()
    begin
        Initialize();

        RunWizard('t-testfield', 7, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_TableEmptyError()
    begin
        Initialize();

        RunWizard('t-empty', 7, false, '| Dialog |  | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_TableWritesThenError()
    begin
        Initialize();

        RunWizard('t-write', 7, false, '| Dialog | CEM save error | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_TableConfirm()
    begin
        Initialize();

        RunWizard('t-confirm', 7, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_TableMessage()
    begin
        Initialize();

        RunWizard('t-message', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_QueryError()
    begin
        Initialize();

        RunWizard('q-error', 7, false, '| MissingUIHandler | Unhandled UI: Message CEM query close error | T-mod EDIT; Q-wizard OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_QueryRefuses()
    begin
        Initialize();

        RunWizard('q-false', 7, false, '| FormCloseNotAllowed | The page cannot be closed at this time. | T-mod EDIT; Q-wizard OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_CloseError()
    begin
        Initialize();

        RunWizard('c-error', 7, false, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | T-mod EDIT; Q-wizard OK; C-wizard; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditError_CloseConfirm()
    begin
        Initialize();

        RunWizard('c-confirm', 7, false, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | T-mod EDIT; Q-wizard OK; C-wizard; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_NoError()
    begin
        Initialize();

        RunWizard('none', 8, false, '| TestActionNotFound | The built-in action = Cancel is not found on the page. | T-mod EDIT; Q-wizard OK; C-wizard; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_TableError()
    begin
        Initialize();

        RunWizard('t-error', 8, false, '| Dialog | CEM save error | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_TableTestField()
    begin
        Initialize();

        RunWizard('t-testfield', 8, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_TableEmptyError()
    begin
        Initialize();

        RunWizard('t-empty', 8, false, '| Dialog |  | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_TableWritesThenError()
    begin
        Initialize();

        RunWizard('t-write', 8, false, '| Dialog | CEM save error | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_TableConfirm()
    begin
        Initialize();

        RunWizard('t-confirm', 8, false, '| MissingUIHandler | Unhandled UI: Confirm CEM save confirm? | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_TableMessage()
    begin
        Initialize();

        RunWizard('t-message', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM save message | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_QueryError()
    begin
        Initialize();

        RunWizard('q-error', 8, false, '| MissingUIHandler | Unhandled UI: Message CEM query close error | T-mod EDIT; Q-wizard OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_QueryRefuses()
    begin
        Initialize();

        RunWizard('q-false', 8, false, '| FormCloseNotAllowed | The page cannot be closed at this time. | T-mod EDIT; Q-wizard OK; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_CloseError()
    begin
        Initialize();

        RunWizard('c-error', 8, false, '| TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | T-mod EDIT; Q-wizard OK; C-wizard; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditCancel_CloseConfirm()
    begin
        Initialize();

        RunWizard('c-confirm', 8, false, '| TestWrapped | One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm? | T-mod EDIT; Q-wizard OK; C-wizard; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditClose_NoError()
    begin
        Initialize();

        RunWizard('none', 9, false, '| Dialog | returned | T-mod EDIT; Q-wizard OK; C-wizard; returned, last error <|>; R1=EDIT (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditClose_TableError()
    begin
        Initialize();

        RunWizard('t-error', 9, false, '| TestWrapped | CEM save error | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditClose_TableTestField()
    begin
        Initialize();

        RunWizard('t-testfield', 9, false, '| TestField | Name must have a value in CEM Row: Code=. It cannot be zero or empty. | T-mod EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditClose_TableEmptyError()
    begin
        Initialize();

        RunWizard('t-empty', 9, false, '| Dialog | returned | T-mod EDIT; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditClose_TableWritesThenError()
    begin
        Initialize();

        RunWizard('t-write', 9, false, '| TestWrapped | CEM save error | T-mod EDIT; T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditClose_TableConfirm()
    begin
        Initialize();

        RunWizard('t-confirm', 9, false, '| TestWrapped | Unhandled UI: Confirm CEM save confirm? | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_EditClose_TableMessage()
    begin
        Initialize();

        RunWizard('t-message', 9, false, '| TestWrapped | Unhandled UI: Message CEM save message | T-mod EDIT; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewReturns_NoError()
    begin
        Initialize();

        RunWizard('none', 10, false, '| Dialog | returned | T-ins ; T-mod NEW; Q-wizard OK; C-wizard; returned, last error <|>; =NEW R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewReturns_TableError()
    begin
        Initialize();

        RunWizard('t-error', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewReturns_TableTestField()
    begin
        Initialize();

        RunWizard('t-testfield', 10, false, '| Dialog | returned | T-ins ; T-ins NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewReturns_TableEmptyError()
    begin
        Initialize();

        RunWizard('t-empty', 10, false, '| Dialog | returned | T-ins ; T-ins NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewReturns_TableWritesThenError()
    begin
        Initialize();

        RunWizard('t-write', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewReturns_TableConfirm()
    begin
        Initialize();

        RunWizard('t-confirm', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewReturns_TableMessage()
    begin
        Initialize();

        RunWizard('t-message', 10, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewOk_NoError()
    begin
        Initialize();

        RunWizard('none', 11, false, '| Dialog | returned | T-ins ; T-mod NEW; Q-wizard OK; C-wizard; returned, last error <|>; =NEW R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewOk_TableError()
    begin
        Initialize();

        RunWizard('t-error', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewOk_TableTestField()
    begin
        Initialize();

        RunWizard('t-testfield', 11, false, '| Dialog | returned | T-ins ; T-ins NEW; T-ins NEW; T-ins NEW; returned, last error <TestField|Name must have a value in CEM Row: Code=. It cannot be zero or empty.>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewOk_TableEmptyError()
    begin
        Initialize();

        RunWizard('t-empty', 11, false, '| Dialog | returned | T-ins ; T-ins NEW; T-ins NEW; T-ins NEW; returned, last error <Dialog|>; R1=start (2 lines); | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewOk_TableWritesThenError()
    begin
        Initialize();

        RunWizard('t-write', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''CEM save error'' | T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewOk_TableConfirm()
    begin
        Initialize();

        RunWizard('t-confirm', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Confirm CEM save confirm?'' | T-ins ; | R1=start (2 lines)');
    end;

    [Test]
    [HandlerFunctions('WizardSaves')]
    procedure WizardRun_NewOk_TableMessage()
    begin
        Initialize();

        RunWizard('t-message', 11, false, '| TestValidation | Validation error for Field: ,  Message = ''Unhandled UI: Message CEM save message'' | T-ins ; | R1=start (2 lines)');
    end;
}

// What the save of the three pages does, and the runs from a procedure.
codeunit 88246 "CEM Save"
{
    SingleInstance = true;

    var
        Cfg: Codeunit "CEM Cfg";
        Source: Text;
        HandlerMode: Integer;

    procedure Set(NewSource: Text; NewMode: Integer)
    begin
        Source := NewSource;
        HandlerMode := NewMode;
    end;

    procedure Mode(): Integer
    begin
        exit(HandlerMode);
    end;

    procedure Query(Where: Text; CloseAction: Action): Boolean
    begin
        Cfg.Add('Q-' + Where + ' ' + Format(CloseAction));
        if Source = 'q-error' then
            Error('CEM query close error');
        exit(Source <> 'q-false');
    end;

    procedure Closed(Where: Text)
    begin
        Cfg.Add('C-' + Where);
        case Source of
            'c-error':
                Error('CEM close page error');
            'c-confirm':
                if Confirm('CEM close confirm?') then;
        end;
    end;

    procedure PageSave(Where: Text; NewName: Text): Boolean
    begin
        Cfg.Add(Where + ' ' + NewName);
        if CopyStr(Source, 1, 2) = 'm-' then
            Fail(CopyStr(Source, 3));
        exit(Source <> 'm-false');
    end;

    procedure TableSave(Where: Text; NewName: Text)
    begin
        Cfg.Add(Where + ' ' + NewName);
        if CopyStr(Source, 1, 2) = 't-' then
            Fail(CopyStr(Source, 3));
    end;

    procedure Rows() Result: Text
    var
        Row: Record "CEM Save Row";
        Line: Record "CEM Line";
    begin
        if Row.FindSet() then
            repeat
                Result += Row."Code" + '=' + Row.Name + ' ';
            until Row.Next() = 0;
        Result += '(' + Format(Line.Count()) + ' lines)';
    end;

    local procedure Fail(How: Text)
    var
        Row: Record "CEM Row";
        Info: ErrorInfo;
    begin
        case How of
            'error':
                Error('CEM save error');
            'testfield':
                Row.TestField(Name);
            'empty':
                Error('');
            'info':
                begin
                    Info.Message := 'CEM save info';
                    Error(Info);
                end;
            'write':
                begin
                    AddLine();
                    Error('CEM save error');
                end;
            'commit':
                begin
                    AddLine();
                    Commit();
                    Error('CEM save error');
                end;
            'confirm':
                if Confirm('CEM save confirm?') then;
            'message':
                Message('CEM save message');
            'catch':
                if Failed() then;
        end;
    end;

    [TryFunction]
    local procedure Failed()
    begin
        Error('CEM caught in the save');
    end;

    local procedure AddLine()
    var
        Line: Record "CEM Line";
    begin
        Line.DocCode := 'R1';
        Line.LineNo := 8;
        Line.Insert();
    end;

    procedure RunCard(var Row: Record "CEM Save Row")
    begin
        Page.Run(Page::"CEM Save Card", Row);
    end;

    procedure RunCardVar(var Row: Record "CEM Save Row")
    var
        PageVar: Page "CEM Save Card";
    begin
        PageVar.SetRecord(Row);
        PageVar.Run();
    end;

    procedure RunList(var Row: Record "CEM Save Row")
    begin
        Page.Run(Page::"CEM Save List", Row);
    end;

    procedure RunWizard(var Row: Record "CEM Save Row")
    var
        PageVar: Page "CEM Save Wizard";
    begin
        PageVar.SetRecord(Row);
        PageVar.Run();
    end;
}

table 88247 "CEM Save Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Saves: Codeunit "CEM Save";
    begin
        if Rec.Name <> 'start' then
            Saves.TableSave('T-ins', Rec.Name);
    end;

    trigger OnModify()
    var
        Saves: Codeunit "CEM Save";
    begin
        Saves.TableSave('T-mod', Rec.Name);
    end;
}

page 88248 "CEM Save Card"
{
    PageType = Card;
    SourceTable = "CEM Save Row";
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
        Saves: Codeunit "CEM Save";

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(Saves.PageSave('I-card', Rec.Name));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(Saves.PageSave('M-card', Rec.Name));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Saves.Query('card', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Saves.Closed('card');
    end;
}

page 88249 "CEM Save List"
{
    PageType = List;
    SourceTable = "CEM Save Row";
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
        Saves: Codeunit "CEM Save";

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(Saves.PageSave('I-list', Rec.Name));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(Saves.PageSave('M-list', Rec.Name));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Saves.Query('list', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Saves.Closed('list');
    end;
}

page 88250 "CEM Save Wizard"
{
    PageType = NavigatePage;
    SourceTable = "CEM Save Row";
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
        Saves: Codeunit "CEM Save";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Saves.Query('wizard', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Saves.Closed('wizard');
    end;
}
