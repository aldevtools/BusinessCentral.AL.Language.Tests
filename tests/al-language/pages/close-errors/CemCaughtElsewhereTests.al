// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application#handler-methods
// Scope: in-scope
// singleinstance-shared-on-purpose: codeunit "CEM Caught Triggers" holds which page trigger catches an error; every test sets it first (Initialize)
// local object: the handlers, and the page triggers that catch an error, are what is under test
// Fixtures used: Assert (60021); the CEM fixtures of CemFixtures.al (objects 99500..99512, codeunit 99512 sets the scene);
//   codeunit 97347 "CEM Caught Failing" of CemHandlerCaughtErrors.al (fails)
// Probe (al-runner issue 10306): an error is caught while a page run with a handler is open, and the page then closes.
//   CemHandlerCaughtErrors.al, CemPageHandlerCaughtTests.al, CemDocumentCaughtTests.al and CemRunCaughtWaysTests.al have the
//   handler's own catches of an Error with a text. This file asks who else can catch it, which other errors, and a write beside it.
// Area: HOW the error is caught x HOW the page closes; every cell is one test, <page run>_<close>_<how it was caught>:
//   - caught in the handler: an Error with asserterror, a TryFunction, Codeunit.Run, JsonObject.ReadFrom (Text and InStream),
//     JsonArray.ReadFrom, JsonToken.ReadFrom; a TestField, FieldError, Evaluate, Get or division error with asserterror, a TestField
//     error with a TryFunction and with Codeunit.Run;
//   - caught by other code the handler starts: a PageHandler or ModalPageHandler inside it, a ConfirmHandler, a MessageHandler, an event
//     subscriber, an isolated event;
//   - with an Insert before the caught statement, inside it, after it, or committed before it;
//   - closes: Page.Run of the card (the handler raises, returns, returns while OnQueryClosePage raises, types a value and invokes OK while
//     OnModifyRecord raises), Page.RunModal of the card and the list (the handler raises), Page.RunModal of the document (the handler
//     raises, types a value the table refuses, types a value and invokes OK while OnQueryClosePage raises, invokes OK over a line the
//     table refuses).
//   Then a trigger of the page catches the error (OnQueryClosePage, OnClosePage, OnModifyRecord of the card and of the document),
//   <page run>_<trigger>Catches_<close>.
// Reading of a cell: what the run returned, the triggers and the rows then (only when it came back) | the error code | the error
//   text | the triggers | the rows after the error took back what was not committed.
// Measured: a caught error changes nothing, whoever caught it, with one exception. When a close trigger catches an error after the
//   handler raised one, GetLastErrorText gives the caught error, not the handler's: here Page.Run and Page.RunModal stand in the
//   asserterror itself. With the run in a procedure it gives the handler's error (CemRunBesideTests.al, ViaCodeunit).
// The order of the tests matters only for the log: after an OK that a line's table refused, the closes of the document can run in the next
//   Page.Run of the codeunit, so the plain runs come first.
// Skipped: a table field trigger or a part's trigger that catches; request pages and TestPage.Trap (no such close here).
// BC versions: 28.5 (local W1 container).

codeunit 88300 "CEM Caught Elsewhere Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Triggers: Codeunit "CEM Caught Triggers";
        Catch: Integer;

    local procedure Initialize()
    begin
        Catch := 0;
        Triggers.CatchIn('');
        Help.Setup('none', '', 0);
    end;

    // What the handler does before it handles the page.
    local procedure CatchErrors()
    var
        Row: Record "CEM Row";
        Publisher: Codeunit "CEM Caught Publisher";
        Obj: JsonObject;
        Arr: JsonArray;
        Tok: JsonToken;
        Num: Integer;
    begin
        case Catch of
            1:
                asserterror Error('CEM caught error');
            2:
                if TryRaise() then;
            5:
                if Codeunit.Run(Codeunit::"CEM Caught Failing") then;
            6:
                if Obj.ReadFrom('x') then;
            10:
                asserterror Row.TestField(Note);
            11:
                if Arr.ReadFrom('x') then;
            12:
                if Tok.ReadFrom('x') then;
            13:
                asserterror Num := 1 div Num;
            14:
                asserterror Row.Get('NONE');
            15:
                asserterror Row.FieldError(Note);
            16:
                asserterror Evaluate(Num, 'x');
            17:
                if TryTestField() then;
            18:
                if Codeunit.Run(Codeunit::"CEM Caught Field") then;
            19:
                ReadFromAStream();
            20:
                Page.Run(Page::"CEM Caught Plain");
            21:
                Page.RunModal(Page::"CEM Caught Plain");
            22:
                if Confirm('CEM nested confirm?') then;
            23:
                Message('CEM nested message');
            24:
                Publisher.OnCatch();
            25:
                Publisher.OnRaise();
            30:
                begin
                    WriteLine();
                    asserterror Error('CEM caught error');
                end;
            31:
                asserterror begin
                    WriteLine();
                    Error('CEM caught error');
                end;
            32:
                begin
                    asserterror Error('CEM caught error');
                    WriteLine();
                end;
            33:
                begin
                    if TryRaise() then;
                    WriteLine();
                end;
            34:
                begin
                    WriteLine();
                    Commit();
                    asserterror Error('CEM caught error');
                end;
        end;
    end;

    local procedure WriteLine()
    var
        Line: Record "CEM Line";
    begin
        Line.DocCode := 'R1';
        Line.LineNo := 9;
        Line.Qty := 9;
        Line.Insert();
    end;

    local procedure ReadFromAStream()
    var
        Blob: Record "CEM Caught Blob" temporary;
        Obj: JsonObject;
        OutS: OutStream;
        InS: InStream;
    begin
        Blob.Data.CreateOutStream(OutS);
        OutS.WriteText('x');
        Blob.Data.CreateInStream(InS);
        if Obj.ReadFrom(InS) then;
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('CEM caught error');
    end;

    [TryFunction]
    local procedure TryTestField()
    var
        Row: Record "CEM Row";
    begin
        Row.TestField(Note);
    end;

    // How the call ended (what it returned, the triggers and the rows then, when it came back), the error, the triggers and
    // the rows after the error took back what was not committed.
    local procedure Check(Seen: Text; Expected: Text)
    begin
        Seen += ' | ' + GetLastErrorCode() + ' | ' + GetLastErrorText() + ' | ' + Cfg.Take() + '| ' + Help.Names();
        Cfg.Quiet();
        Triggers.CatchIn('');
        Assert.AreEqual(Expected, Seen, 'how the call ended, the triggers and the rows');
    end;

    local procedure RunCard(Source: Text; Mode: Integer; NewCatch: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup(Source, 'card', Mode);
        Catch := NewCatch;
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Page.Run(Page::"CEM Card", Row);
            Seen := 'ran' + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunCardModal(Source: Text; Mode: Integer; NewCatch: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup(Source, 'card', Mode);
        Catch := NewCatch;
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunListModal(Source: Text; Mode: Integer; NewCatch: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup(Source, 'list', Mode);
        Catch := NewCatch;
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunDoc(Source: Text; Mode: Integer; NewCatch: Integer; Expected: Text)
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup(Source, 'doc', Mode);
        Catch := NewCatch;
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunOwnCard(Source: Text; Mode: Integer; Place: Text; Expected: Text)
    var
        Row: Record "CEM Row";
        Seen: Text;
    begin
        Help.Setup(Source, 'card', Mode);
        Catch := 0;
        Triggers.CatchIn(Place);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Page.Run(Page::"CEM Caught Card", Row);
            Seen := 'ran' + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunOwnCardModal(Source: Text; Mode: Integer; Place: Text; Expected: Text)
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup(Source, 'card', Mode);
        Catch := 0;
        Triggers.CatchIn(Place);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Caught Card", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    local procedure RunOwnDoc(Source: Text; Mode: Integer; Place: Text; Expected: Text)
    var
        Row: Record "CEM Row";
        Res: Action;
        Seen: Text;
    begin
        Help.Setup(Source, 'doc', Mode);
        Catch := 0;
        Triggers.CatchIn(Place);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Caught Doc", Row);
            Seen := Format(Res) + ' ' + Cfg.Peek() + Help.Names();
            Error('returned');
        end;
        Check(Seen, Expected);
    end;

    [PageHandler]
    procedure CardCatches(var P: TestPage "CEM Card")
    begin
        CatchErrors();
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            4:
                P.Name.SetValue('EDIT');
            5:
                begin
                    P.Name.SetValue('EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
        end;
    end;

    [ModalPageHandler]
    procedure CardModalCatches(var P: TestPage "CEM Card")
    begin
        CatchErrors();
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            4:
                P.Name.SetValue('EDIT');
            5:
                begin
                    P.Name.SetValue('EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
        end;
    end;

    [ModalPageHandler]
    procedure ListModalCatches(var P: TestPage "CEM List")
    begin
        CatchErrors();
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            4:
                P.Name.SetValue('EDIT');
            5:
                begin
                    P.Name.SetValue('EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
        end;
    end;

    [ModalPageHandler]
    procedure DocModalCatches(var P: TestPage "CEM Doc")
    begin
        CatchErrors();
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            4:
                P.Name.SetValue('EDIT');
            5:
                begin
                    P.Name.SetValue('EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            9:
                begin
                    P.Name.SetValue('FAILMOD');
                    P.OK().Invoke();
                end;
            12:
                begin
                    P.Lines.First();
                    P.Lines.Qty.SetValue(-1);
                    P.OK().Invoke();
                end;
        end;
    end;

    [PageHandler]
    procedure OwnCardRun(var P: TestPage "CEM Caught Card")
    begin
        CatchErrors();
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            4:
                P.Name.SetValue('EDIT');
            5:
                begin
                    P.Name.SetValue('EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
        end;
    end;

    [ModalPageHandler]
    procedure OwnCardModalRun(var P: TestPage "CEM Caught Card")
    begin
        CatchErrors();
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            4:
                P.Name.SetValue('EDIT');
            5:
                begin
                    P.Name.SetValue('EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
        end;
    end;

    [ModalPageHandler]
    procedure OwnDocModalRun(var P: TestPage "CEM Caught Doc")
    begin
        CatchErrors();
        case Cfg.Mode() of
            1:
                P.OK().Invoke();
            4:
                P.Name.SetValue('EDIT');
            5:
                begin
                    P.Name.SetValue('EDIT');
                    P.OK().Invoke();
                end;
            7:
                Error('CEM handler error');
            9:
                begin
                    P.Name.SetValue('FAILMOD');
                    P.OK().Invoke();
                end;
            12:
                begin
                    P.Lines.First();
                    P.Lines.Qty.SetValue(-1);
                    P.OK().Invoke();
                end;
        end;
    end;

    [PageHandler]
    procedure PlainRun(var P: TestPage "CEM Caught Plain")
    begin
        asserterror Error('CEM caught error');
    end;

    [ModalPageHandler]
    procedure PlainModal(var P: TestPage "CEM Caught Plain")
    begin
        asserterror Error('CEM caught error');
    end;

    [ConfirmHandler]
    procedure ConfirmCatches(Question: Text; var Reply: Boolean)
    begin
        asserterror Error('CEM caught error');
        Reply := true;
    end;

    [MessageHandler]
    procedure MessageCatches(Text: Text)
    begin
        asserterror Error('CEM caught error');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_AssertError()
    begin
        Initialize();

        RunCard('none', 7, 1, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_TryFunction()
    begin
        Initialize();

        RunCard('none', 7, 2, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_CodeunitRun()
    begin
        Initialize();

        RunCard('none', 7, 5, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_JsonObjectReadFrom()
    begin
        Initialize();

        RunCard('none', 7, 6, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_TestField()
    begin
        Initialize();

        RunCard('none', 7, 10, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_JsonArrayReadFrom()
    begin
        Initialize();

        RunCard('none', 7, 11, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_JsonTokenReadFrom()
    begin
        Initialize();

        RunCard('none', 7, 12, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_DivisionByZero()
    begin
        Initialize();

        RunCard('none', 7, 13, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_GetOfAMissingRow()
    begin
        Initialize();

        RunCard('none', 7, 14, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_FieldError()
    begin
        Initialize();

        RunCard('none', 7, 15, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_Evaluate()
    begin
        Initialize();

        RunCard('none', 7, 16, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_TryFunctionTestField()
    begin
        Initialize();

        RunCard('none', 7, 17, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_CodeunitRunTestField()
    begin
        Initialize();

        RunCard('none', 7, 18, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_JsonObjectReadFromStream()
    begin
        Initialize();

        RunCard('none', 7, 19, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,PlainRun')]
    procedure CardRun_HandlerError_InANestedPageHandler()
    begin
        Initialize();

        RunCard('none', 7, 20, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,PlainModal')]
    procedure CardRun_HandlerError_InANestedModalHandler()
    begin
        Initialize();

        RunCard('none', 7, 21, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,ConfirmCatches')]
    procedure CardRun_HandlerError_InAConfirmHandler()
    begin
        Initialize();

        RunCard('none', 7, 22, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,MessageCatches')]
    procedure CardRun_HandlerError_InAMessageHandler()
    begin
        Initialize();

        RunCard('none', 7, 23, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_InASubscriber()
    begin
        Initialize();

        RunCard('none', 7, 24, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_ByAnIsolatedEvent()
    begin
        Initialize();

        RunCard('none', 7, 25, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_AfterAWrite()
    begin
        Initialize();

        RunCard('none', 7, 30, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_InsideWithAWrite()
    begin
        Initialize();

        RunCard('none', 7, 31, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_ThenAWrite()
    begin
        Initialize();

        RunCard('none', 7, 32, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_TryFunctionThenAWrite()
    begin
        Initialize();

        RunCard('none', 7, 33, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerError_WriteCommitThenCatch()
    begin
        Initialize();

        RunCard('none', 7, 34, ' | Dialog | CEM handler error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_AssertError()
    begin
        Initialize();

        RunCard('none', 0, 1, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_TryFunction()
    begin
        Initialize();

        RunCard('none', 0, 2, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_CodeunitRun()
    begin
        Initialize();

        RunCard('none', 0, 5, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_JsonObjectReadFrom()
    begin
        Initialize();

        RunCard('none', 0, 6, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_TestField()
    begin
        Initialize();

        RunCard('none', 0, 10, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_JsonArrayReadFrom()
    begin
        Initialize();

        RunCard('none', 0, 11, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_JsonTokenReadFrom()
    begin
        Initialize();

        RunCard('none', 0, 12, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_DivisionByZero()
    begin
        Initialize();

        RunCard('none', 0, 13, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_GetOfAMissingRow()
    begin
        Initialize();

        RunCard('none', 0, 14, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_FieldError()
    begin
        Initialize();

        RunCard('none', 0, 15, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_Evaluate()
    begin
        Initialize();

        RunCard('none', 0, 16, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_TryFunctionTestField()
    begin
        Initialize();

        RunCard('none', 0, 17, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_CodeunitRunTestField()
    begin
        Initialize();

        RunCard('none', 0, 18, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_JsonObjectReadFromStream()
    begin
        Initialize();

        RunCard('none', 0, 19, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,PlainRun')]
    procedure CardRun_HandlerReturns_InANestedPageHandler()
    begin
        Initialize();

        RunCard('none', 0, 20, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,PlainModal')]
    procedure CardRun_HandlerReturns_InANestedModalHandler()
    begin
        Initialize();

        RunCard('none', 0, 21, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,ConfirmCatches')]
    procedure CardRun_HandlerReturns_InAConfirmHandler()
    begin
        Initialize();

        RunCard('none', 0, 22, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,MessageCatches')]
    procedure CardRun_HandlerReturns_InAMessageHandler()
    begin
        Initialize();

        RunCard('none', 0, 23, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_InASubscriber()
    begin
        Initialize();

        RunCard('none', 0, 24, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_ByAnIsolatedEvent()
    begin
        Initialize();

        RunCard('none', 0, 25, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_AfterAWrite()
    begin
        Initialize();

        RunCard('none', 0, 30, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_InsideWithAWrite()
    begin
        Initialize();

        RunCard('none', 0, 31, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_ThenAWrite()
    begin
        Initialize();

        RunCard('none', 0, 32, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_TryFunctionThenAWrite()
    begin
        Initialize();

        RunCard('none', 0, 33, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_HandlerReturns_WriteCommitThenCatch()
    begin
        Initialize();

        RunCard('none', 0, 34, 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_AssertError()
    begin
        Initialize();

        RunCard('query', 0, 1, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_TryFunction()
    begin
        Initialize();

        RunCard('query', 0, 2, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_CodeunitRun()
    begin
        Initialize();

        RunCard('query', 0, 5, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_JsonObjectReadFrom()
    begin
        Initialize();

        RunCard('query', 0, 6, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_TestField()
    begin
        Initialize();

        RunCard('query', 0, 10, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_JsonArrayReadFrom()
    begin
        Initialize();

        RunCard('query', 0, 11, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_JsonTokenReadFrom()
    begin
        Initialize();

        RunCard('query', 0, 12, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_DivisionByZero()
    begin
        Initialize();

        RunCard('query', 0, 13, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_GetOfAMissingRow()
    begin
        Initialize();

        RunCard('query', 0, 14, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_FieldError()
    begin
        Initialize();

        RunCard('query', 0, 15, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_Evaluate()
    begin
        Initialize();

        RunCard('query', 0, 16, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_TryFunctionTestField()
    begin
        Initialize();

        RunCard('query', 0, 17, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_CodeunitRunTestField()
    begin
        Initialize();

        RunCard('query', 0, 18, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_JsonObjectReadFromStream()
    begin
        Initialize();

        RunCard('query', 0, 19, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,PlainRun')]
    procedure CardRun_QueryCloseError_InANestedPageHandler()
    begin
        Initialize();

        RunCard('query', 0, 20, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,PlainModal')]
    procedure CardRun_QueryCloseError_InANestedModalHandler()
    begin
        Initialize();

        RunCard('query', 0, 21, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,ConfirmCatches')]
    procedure CardRun_QueryCloseError_InAConfirmHandler()
    begin
        Initialize();

        RunCard('query', 0, 22, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,MessageCatches')]
    procedure CardRun_QueryCloseError_InAMessageHandler()
    begin
        Initialize();

        RunCard('query', 0, 23, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_InASubscriber()
    begin
        Initialize();

        RunCard('query', 0, 24, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_ByAnIsolatedEvent()
    begin
        Initialize();

        RunCard('query', 0, 25, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_AfterAWrite()
    begin
        Initialize();

        RunCard('query', 0, 30, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_InsideWithAWrite()
    begin
        Initialize();

        RunCard('query', 0, 31, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_ThenAWrite()
    begin
        Initialize();

        RunCard('query', 0, 32, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_TryFunctionThenAWrite()
    begin
        Initialize();

        RunCard('query', 0, 33, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_QueryCloseError_WriteCommitThenCatch()
    begin
        Initialize();

        RunCard('query', 0, 34, 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_AssertError()
    begin
        Initialize();

        RunCard('modrec', 5, 1, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_TryFunction()
    begin
        Initialize();

        RunCard('modrec', 5, 2, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_CodeunitRun()
    begin
        Initialize();

        RunCard('modrec', 5, 5, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_JsonObjectReadFrom()
    begin
        Initialize();

        RunCard('modrec', 5, 6, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_TestField()
    begin
        Initialize();

        RunCard('modrec', 5, 10, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_JsonArrayReadFrom()
    begin
        Initialize();

        RunCard('modrec', 5, 11, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_JsonTokenReadFrom()
    begin
        Initialize();

        RunCard('modrec', 5, 12, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_DivisionByZero()
    begin
        Initialize();

        RunCard('modrec', 5, 13, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_GetOfAMissingRow()
    begin
        Initialize();

        RunCard('modrec', 5, 14, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_FieldError()
    begin
        Initialize();

        RunCard('modrec', 5, 15, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_Evaluate()
    begin
        Initialize();

        RunCard('modrec', 5, 16, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_TryFunctionTestField()
    begin
        Initialize();

        RunCard('modrec', 5, 17, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_CodeunitRunTestField()
    begin
        Initialize();

        RunCard('modrec', 5, 18, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_JsonObjectReadFromStream()
    begin
        Initialize();

        RunCard('modrec', 5, 19, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,PlainRun')]
    procedure CardRun_EditOkPageModifyError_InANestedPageHandler()
    begin
        Initialize();

        RunCard('modrec', 5, 20, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,PlainModal')]
    procedure CardRun_EditOkPageModifyError_InANestedModalHandler()
    begin
        Initialize();

        RunCard('modrec', 5, 21, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,ConfirmCatches')]
    procedure CardRun_EditOkPageModifyError_InAConfirmHandler()
    begin
        Initialize();

        RunCard('modrec', 5, 22, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches,MessageCatches')]
    procedure CardRun_EditOkPageModifyError_InAMessageHandler()
    begin
        Initialize();

        RunCard('modrec', 5, 23, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_InASubscriber()
    begin
        Initialize();

        RunCard('modrec', 5, 24, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_ByAnIsolatedEvent()
    begin
        Initialize();

        RunCard('modrec', 5, 25, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_AfterAWrite()
    begin
        Initialize();

        RunCard('modrec', 5, 30, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_InsideWithAWrite()
    begin
        Initialize();

        RunCard('modrec', 5, 31, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_ThenAWrite()
    begin
        Initialize();

        RunCard('modrec', 5, 32, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_TryFunctionThenAWrite()
    begin
        Initialize();

        RunCard('modrec', 5, 33, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardCatches')]
    procedure CardRun_EditOkPageModifyError_WriteCommitThenCatch()
    begin
        Initialize();

        RunCard('modrec', 5, 34, 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_QueryCloseCatches_HandlerError()
    begin
        Initialize();

        RunOwnCard('none', 7, 'QueryClose', ' | Dialog | CEM caught error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_QueryCloseCatches_HandlerReturns()
    begin
        Initialize();

        RunOwnCard('none', 0, 'QueryClose', 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_QueryCloseCatches_Ok()
    begin
        Initialize();

        RunOwnCard('none', 1, 'QueryClose', 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_ClosePageCatches_HandlerError()
    begin
        Initialize();

        RunOwnCard('none', 7, 'ClosePage', ' | Dialog | CEM caught error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_ClosePageCatches_HandlerReturns()
    begin
        Initialize();

        RunOwnCard('none', 0, 'ClosePage', 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_ClosePageCatches_Ok()
    begin
        Initialize();

        RunOwnCard('none', 1, 'ClosePage', 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_ModifyRecordCatches_EditReturns()
    begin
        Initialize();

        RunOwnCard('none', 4, 'ModifyRecord', 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_QueryCloseCatches_QueryCloseError()
    begin
        Initialize();

        RunOwnCard('query', 0, 'QueryClose', 'ran Q-card OK; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_QueryCloseCatches_ClosePageError()
    begin
        Initialize();

        RunOwnCard('close', 0, 'QueryClose', 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_QueryCloseCatches_EditOk()
    begin
        Initialize();

        RunOwnCard('none', 5, 'QueryClose', 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_ModifyRecordCatches_EditOk()
    begin
        Initialize();

        RunOwnCard('none', 5, 'ModifyRecord', 'ran M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_QueryCloseCatches_EditOkQueryCloseError()
    begin
        Initialize();

        RunOwnCard('query', 5, 'QueryClose', ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_ClosePageCatches_ClosePageError()
    begin
        Initialize();

        RunOwnCard('close', 0, 'ClosePage', 'ran Q-card OK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_QueryCloseCatches_OkClosePageError()
    begin
        Initialize();

        RunOwnCard('close', 1, 'QueryClose', ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card OK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_ModifyRecordCatches_EditOkQueryCloseError()
    begin
        Initialize();

        RunOwnCard('query', 5, 'ModifyRecord', ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card OK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardRun')]
    procedure CardRun_ModifyRecordCatches_EditOkPageModifyError()
    begin
        Initialize();

        RunOwnCard('modrec', 5, 'ModifyRecord', 'ran M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_QueryCloseCatches_HandlerError()
    begin
        Initialize();

        RunOwnCardModal('none', 7, 'QueryClose', ' | Dialog | CEM caught error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_QueryCloseCatches_HandlerReturns()
    begin
        Initialize();

        RunOwnCardModal('none', 0, 'QueryClose', 'LookupCancel Q-card LookupCancel; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_QueryCloseCatches_Ok()
    begin
        Initialize();

        RunOwnCardModal('none', 1, 'QueryClose', 'LookupOK Q-card LookupOK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card LookupOK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_ClosePageCatches_HandlerError()
    begin
        Initialize();

        RunOwnCardModal('none', 7, 'ClosePage', ' | Dialog | CEM caught error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_ClosePageCatches_HandlerReturns()
    begin
        Initialize();

        RunOwnCardModal('none', 0, 'ClosePage', 'LookupCancel Q-card LookupCancel; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_ClosePageCatches_Ok()
    begin
        Initialize();

        RunOwnCardModal('none', 1, 'ClosePage', 'LookupOK Q-card LookupOK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-card LookupOK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_ModifyRecordCatches_EditReturns()
    begin
        Initialize();

        RunOwnCardModal('none', 4, 'ModifyRecord', 'LookupCancel M-card EDIT; T-mod R1 EDIT; Q-card LookupCancel; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_QueryCloseCatches_QueryCloseError()
    begin
        Initialize();

        RunOwnCardModal('query', 0, 'QueryClose', ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-card LookupCancel; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_QueryCloseCatches_ClosePageError()
    begin
        Initialize();

        RunOwnCardModal('close', 0, 'QueryClose', ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_QueryCloseCatches_EditOk()
    begin
        Initialize();

        RunOwnCardModal('none', 5, 'QueryClose', 'LookupOK M-card EDIT; T-mod R1 EDIT; Q-card LookupOK; C-card; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card LookupOK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_ModifyRecordCatches_EditOk()
    begin
        Initialize();

        RunOwnCardModal('none', 5, 'ModifyRecord', 'LookupOK M-card EDIT; T-mod R1 EDIT; Q-card LookupOK; C-card; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; T-mod R1 EDIT; Q-card LookupOK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_QueryCloseCatches_EditOkQueryCloseError()
    begin
        Initialize();

        RunOwnCardModal('query', 5, 'QueryClose', ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_ClosePageCatches_ClosePageError()
    begin
        Initialize();

        RunOwnCardModal('close', 0, 'ClosePage', ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_QueryCloseCatches_OkClosePageError()
    begin
        Initialize();

        RunOwnCardModal('close', 1, 'QueryClose', ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-card LookupOK; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_ModifyRecordCatches_EditOkQueryCloseError()
    begin
        Initialize();

        RunOwnCardModal('query', 5, 'ModifyRecord', ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-card EDIT; T-mod R1 EDIT; Q-card LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnCardModalRun')]
    procedure CardRunModal_ModifyRecordCatches_EditOkPageModifyError()
    begin
        Initialize();

        RunOwnCardModal('modrec', 5, 'ModifyRecord', 'None M-card EDIT; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-card EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_AssertError()
    begin
        Initialize();

        RunCardModal('none', 7, 1, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_TryFunction()
    begin
        Initialize();

        RunCardModal('none', 7, 2, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_CodeunitRun()
    begin
        Initialize();

        RunCardModal('none', 7, 5, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_JsonObjectReadFrom()
    begin
        Initialize();

        RunCardModal('none', 7, 6, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_TestField()
    begin
        Initialize();

        RunCardModal('none', 7, 10, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_JsonArrayReadFrom()
    begin
        Initialize();

        RunCardModal('none', 7, 11, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_JsonTokenReadFrom()
    begin
        Initialize();

        RunCardModal('none', 7, 12, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_DivisionByZero()
    begin
        Initialize();

        RunCardModal('none', 7, 13, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_GetOfAMissingRow()
    begin
        Initialize();

        RunCardModal('none', 7, 14, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_FieldError()
    begin
        Initialize();

        RunCardModal('none', 7, 15, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_Evaluate()
    begin
        Initialize();

        RunCardModal('none', 7, 16, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_TryFunctionTestField()
    begin
        Initialize();

        RunCardModal('none', 7, 17, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_CodeunitRunTestField()
    begin
        Initialize();

        RunCardModal('none', 7, 18, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_JsonObjectReadFromStream()
    begin
        Initialize();

        RunCardModal('none', 7, 19, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches,PlainRun')]
    procedure CardRunModal_HandlerError_InANestedPageHandler()
    begin
        Initialize();

        RunCardModal('none', 7, 20, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches,PlainModal')]
    procedure CardRunModal_HandlerError_InANestedModalHandler()
    begin
        Initialize();

        RunCardModal('none', 7, 21, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches,ConfirmCatches')]
    procedure CardRunModal_HandlerError_InAConfirmHandler()
    begin
        Initialize();

        RunCardModal('none', 7, 22, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches,MessageCatches')]
    procedure CardRunModal_HandlerError_InAMessageHandler()
    begin
        Initialize();

        RunCardModal('none', 7, 23, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_InASubscriber()
    begin
        Initialize();

        RunCardModal('none', 7, 24, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_ByAnIsolatedEvent()
    begin
        Initialize();

        RunCardModal('none', 7, 25, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_AfterAWrite()
    begin
        Initialize();

        RunCardModal('none', 7, 30, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_InsideWithAWrite()
    begin
        Initialize();

        RunCardModal('none', 7, 31, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_ThenAWrite()
    begin
        Initialize();

        RunCardModal('none', 7, 32, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_TryFunctionThenAWrite()
    begin
        Initialize();

        RunCardModal('none', 7, 33, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('CardModalCatches')]
    procedure CardRunModal_HandlerError_WriteCommitThenCatch()
    begin
        Initialize();

        RunCardModal('none', 7, 34, ' | Dialog | CEM handler error | Q-card LookupCancel; C-card; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_AssertError()
    begin
        Initialize();

        RunListModal('none', 7, 1, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_TryFunction()
    begin
        Initialize();

        RunListModal('none', 7, 2, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_CodeunitRun()
    begin
        Initialize();

        RunListModal('none', 7, 5, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_JsonObjectReadFrom()
    begin
        Initialize();

        RunListModal('none', 7, 6, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_TestField()
    begin
        Initialize();

        RunListModal('none', 7, 10, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_JsonArrayReadFrom()
    begin
        Initialize();

        RunListModal('none', 7, 11, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_JsonTokenReadFrom()
    begin
        Initialize();

        RunListModal('none', 7, 12, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_DivisionByZero()
    begin
        Initialize();

        RunListModal('none', 7, 13, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_GetOfAMissingRow()
    begin
        Initialize();

        RunListModal('none', 7, 14, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_FieldError()
    begin
        Initialize();

        RunListModal('none', 7, 15, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_Evaluate()
    begin
        Initialize();

        RunListModal('none', 7, 16, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_TryFunctionTestField()
    begin
        Initialize();

        RunListModal('none', 7, 17, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_CodeunitRunTestField()
    begin
        Initialize();

        RunListModal('none', 7, 18, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_JsonObjectReadFromStream()
    begin
        Initialize();

        RunListModal('none', 7, 19, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches,PlainRun')]
    procedure ListRunModal_HandlerError_InANestedPageHandler()
    begin
        Initialize();

        RunListModal('none', 7, 20, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches,PlainModal')]
    procedure ListRunModal_HandlerError_InANestedModalHandler()
    begin
        Initialize();

        RunListModal('none', 7, 21, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches,ConfirmCatches')]
    procedure ListRunModal_HandlerError_InAConfirmHandler()
    begin
        Initialize();

        RunListModal('none', 7, 22, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches,MessageCatches')]
    procedure ListRunModal_HandlerError_InAMessageHandler()
    begin
        Initialize();

        RunListModal('none', 7, 23, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_InASubscriber()
    begin
        Initialize();

        RunListModal('none', 7, 24, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_ByAnIsolatedEvent()
    begin
        Initialize();

        RunListModal('none', 7, 25, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_AfterAWrite()
    begin
        Initialize();

        RunListModal('none', 7, 30, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_InsideWithAWrite()
    begin
        Initialize();

        RunListModal('none', 7, 31, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_ThenAWrite()
    begin
        Initialize();

        RunListModal('none', 7, 32, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_TryFunctionThenAWrite()
    begin
        Initialize();

        RunListModal('none', 7, 33, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('ListModalCatches')]
    procedure ListRunModal_HandlerError_WriteCommitThenCatch()
    begin
        Initialize();

        RunListModal('none', 7, 34, ' | Dialog | CEM handler error | Q-list LookupCancel; C-list; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_AssertError()
    begin
        Initialize();

        RunDoc('none', 7, 1, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_TryFunction()
    begin
        Initialize();

        RunDoc('none', 7, 2, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_CodeunitRun()
    begin
        Initialize();

        RunDoc('none', 7, 5, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_JsonObjectReadFrom()
    begin
        Initialize();

        RunDoc('none', 7, 6, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_TestField()
    begin
        Initialize();

        RunDoc('none', 7, 10, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_JsonArrayReadFrom()
    begin
        Initialize();

        RunDoc('none', 7, 11, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_JsonTokenReadFrom()
    begin
        Initialize();

        RunDoc('none', 7, 12, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_DivisionByZero()
    begin
        Initialize();

        RunDoc('none', 7, 13, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_GetOfAMissingRow()
    begin
        Initialize();

        RunDoc('none', 7, 14, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_FieldError()
    begin
        Initialize();

        RunDoc('none', 7, 15, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_Evaluate()
    begin
        Initialize();

        RunDoc('none', 7, 16, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_TryFunctionTestField()
    begin
        Initialize();

        RunDoc('none', 7, 17, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_CodeunitRunTestField()
    begin
        Initialize();

        RunDoc('none', 7, 18, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_JsonObjectReadFromStream()
    begin
        Initialize();

        RunDoc('none', 7, 19, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,PlainRun')]
    procedure DocRunModal_HandlerError_InANestedPageHandler()
    begin
        Initialize();

        RunDoc('none', 7, 20, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,PlainModal')]
    procedure DocRunModal_HandlerError_InANestedModalHandler()
    begin
        Initialize();

        RunDoc('none', 7, 21, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,ConfirmCatches')]
    procedure DocRunModal_HandlerError_InAConfirmHandler()
    begin
        Initialize();

        RunDoc('none', 7, 22, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,MessageCatches')]
    procedure DocRunModal_HandlerError_InAMessageHandler()
    begin
        Initialize();

        RunDoc('none', 7, 23, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_InASubscriber()
    begin
        Initialize();

        RunDoc('none', 7, 24, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_ByAnIsolatedEvent()
    begin
        Initialize();

        RunDoc('none', 7, 25, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_AfterAWrite()
    begin
        Initialize();

        RunDoc('none', 7, 30, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_InsideWithAWrite()
    begin
        Initialize();

        RunDoc('none', 7, 31, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_ThenAWrite()
    begin
        Initialize();

        RunDoc('none', 7, 32, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_TryFunctionThenAWrite()
    begin
        Initialize();

        RunDoc('none', 7, 33, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_HandlerError_WriteCommitThenCatch()
    begin
        Initialize();

        RunDoc('none', 7, 34, ' | Dialog | CEM handler error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_AssertError()
    begin
        Initialize();

        RunDoc('none', 9, 1, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_TryFunction()
    begin
        Initialize();

        RunDoc('none', 9, 2, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_CodeunitRun()
    begin
        Initialize();

        RunDoc('none', 9, 5, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_JsonObjectReadFrom()
    begin
        Initialize();

        RunDoc('none', 9, 6, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_TestField()
    begin
        Initialize();

        RunDoc('none', 9, 10, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_JsonArrayReadFrom()
    begin
        Initialize();

        RunDoc('none', 9, 11, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_JsonTokenReadFrom()
    begin
        Initialize();

        RunDoc('none', 9, 12, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_DivisionByZero()
    begin
        Initialize();

        RunDoc('none', 9, 13, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_GetOfAMissingRow()
    begin
        Initialize();

        RunDoc('none', 9, 14, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_FieldError()
    begin
        Initialize();

        RunDoc('none', 9, 15, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_Evaluate()
    begin
        Initialize();

        RunDoc('none', 9, 16, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_TryFunctionTestField()
    begin
        Initialize();

        RunDoc('none', 9, 17, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_CodeunitRunTestField()
    begin
        Initialize();

        RunDoc('none', 9, 18, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_JsonObjectReadFromStream()
    begin
        Initialize();

        RunDoc('none', 9, 19, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,PlainRun')]
    procedure DocRunModal_RefusedValue_InANestedPageHandler()
    begin
        Initialize();

        RunDoc('none', 9, 20, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,PlainModal')]
    procedure DocRunModal_RefusedValue_InANestedModalHandler()
    begin
        Initialize();

        RunDoc('none', 9, 21, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,ConfirmCatches')]
    procedure DocRunModal_RefusedValue_InAConfirmHandler()
    begin
        Initialize();

        RunDoc('none', 9, 22, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,MessageCatches')]
    procedure DocRunModal_RefusedValue_InAMessageHandler()
    begin
        Initialize();

        RunDoc('none', 9, 23, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_InASubscriber()
    begin
        Initialize();

        RunDoc('none', 9, 24, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_ByAnIsolatedEvent()
    begin
        Initialize();

        RunDoc('none', 9, 25, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_AfterAWrite()
    begin
        Initialize();

        RunDoc('none', 9, 30, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_InsideWithAWrite()
    begin
        Initialize();

        RunDoc('none', 9, 31, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_ThenAWrite()
    begin
        Initialize();

        RunDoc('none', 9, 32, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_TryFunctionThenAWrite()
    begin
        Initialize();

        RunDoc('none', 9, 33, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_RefusedValue_WriteCommitThenCatch()
    begin
        Initialize();

        RunDoc('none', 9, 34, ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_AssertError()
    begin
        Initialize();

        RunDoc('query', 5, 1, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_TryFunction()
    begin
        Initialize();

        RunDoc('query', 5, 2, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_CodeunitRun()
    begin
        Initialize();

        RunDoc('query', 5, 5, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_JsonObjectReadFrom()
    begin
        Initialize();

        RunDoc('query', 5, 6, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_TestField()
    begin
        Initialize();

        RunDoc('query', 5, 10, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_JsonArrayReadFrom()
    begin
        Initialize();

        RunDoc('query', 5, 11, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_JsonTokenReadFrom()
    begin
        Initialize();

        RunDoc('query', 5, 12, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_DivisionByZero()
    begin
        Initialize();

        RunDoc('query', 5, 13, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_GetOfAMissingRow()
    begin
        Initialize();

        RunDoc('query', 5, 14, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_FieldError()
    begin
        Initialize();

        RunDoc('query', 5, 15, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_Evaluate()
    begin
        Initialize();

        RunDoc('query', 5, 16, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_TryFunctionTestField()
    begin
        Initialize();

        RunDoc('query', 5, 17, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_CodeunitRunTestField()
    begin
        Initialize();

        RunDoc('query', 5, 18, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_JsonObjectReadFromStream()
    begin
        Initialize();

        RunDoc('query', 5, 19, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,PlainRun')]
    procedure DocRunModal_EditOkQueryCloseError_InANestedPageHandler()
    begin
        Initialize();

        RunDoc('query', 5, 20, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,PlainModal')]
    procedure DocRunModal_EditOkQueryCloseError_InANestedModalHandler()
    begin
        Initialize();

        RunDoc('query', 5, 21, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,ConfirmCatches')]
    procedure DocRunModal_EditOkQueryCloseError_InAConfirmHandler()
    begin
        Initialize();

        RunDoc('query', 5, 22, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,MessageCatches')]
    procedure DocRunModal_EditOkQueryCloseError_InAMessageHandler()
    begin
        Initialize();

        RunDoc('query', 5, 23, 'None M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; Q-doc LookupCancel; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; Q-doc LookupCancel; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_InASubscriber()
    begin
        Initialize();

        RunDoc('query', 5, 24, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_ByAnIsolatedEvent()
    begin
        Initialize();

        RunDoc('query', 5, 25, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_AfterAWrite()
    begin
        Initialize();

        RunDoc('query', 5, 30, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_InsideWithAWrite()
    begin
        Initialize();

        RunDoc('query', 5, 31, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_ThenAWrite()
    begin
        Initialize();

        RunDoc('query', 5, 32, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_TryFunctionThenAWrite()
    begin
        Initialize();

        RunDoc('query', 5, 33, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_EditOkQueryCloseError_WriteCommitThenCatch()
    begin
        Initialize();

        RunDoc('query', 5, 34, ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_QueryCloseCatches_HandlerError()
    begin
        Initialize();

        RunOwnDoc('none', 7, 'QueryClose', ' | Dialog | CEM caught error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_QueryCloseCatches_HandlerReturns()
    begin
        Initialize();

        RunOwnDoc('none', 0, 'QueryClose', 'LookupCancel Q-doc LookupCancel; C-doc; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_QueryCloseCatches_Ok()
    begin
        Initialize();

        RunOwnDoc('none', 1, 'QueryClose', 'LookupOK Q-doc LookupOK; C-doc; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-doc LookupOK; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_ClosePageCatches_HandlerError()
    begin
        Initialize();

        RunOwnDoc('none', 7, 'ClosePage', ' | Dialog | CEM caught error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_ClosePageCatches_HandlerReturns()
    begin
        Initialize();

        RunOwnDoc('none', 0, 'ClosePage', 'LookupCancel Q-doc LookupCancel; C-doc; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_ClosePageCatches_Ok()
    begin
        Initialize();

        RunOwnDoc('none', 1, 'ClosePage', 'LookupOK Q-doc LookupOK; C-doc; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | Q-doc LookupOK; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_ModifyRecordCatches_EditReturns()
    begin
        Initialize();

        RunOwnDoc('none', 4, 'ModifyRecord', 'LookupCancel M-doc EDIT; T-mod R1 EDIT; Q-doc LookupCancel; C-doc; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_QueryCloseCatches_QueryCloseError()
    begin
        Initialize();

        RunOwnDoc('query', 0, 'QueryClose', ' | MissingUIHandler | Unhandled UI: Message CEM query close error | Q-doc LookupCancel; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_QueryCloseCatches_ClosePageError()
    begin
        Initialize();

        RunOwnDoc('close', 0, 'QueryClose', ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_QueryCloseCatches_EditOk()
    begin
        Initialize();

        RunOwnDoc('none', 5, 'QueryClose', 'LookupOK M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; C-doc; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_ModifyRecordCatches_EditOk()
    begin
        Initialize();

        RunOwnDoc('none', 5, 'ModifyRecord', 'LookupOK M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; C-doc; R1=EDIT/ (1 rows) L1=1 L2=2 | Dialog | returned | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_QueryCloseCatches_EditOkQueryCloseError()
    begin
        Initialize();

        RunOwnDoc('query', 5, 'QueryClose', ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_ClosePageCatches_ClosePageError()
    begin
        Initialize();

        RunOwnDoc('close', 0, 'ClosePage', ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-doc LookupCancel; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_QueryCloseCatches_OkClosePageError()
    begin
        Initialize();

        RunOwnDoc('close', 1, 'QueryClose', ' | TestWrapped | One or more errors occurred while closing the page.\\CEM close page error | Q-doc LookupOK; C-doc; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_ModifyRecordCatches_EditOkQueryCloseError()
    begin
        Initialize();

        RunOwnDoc('query', 5, 'ModifyRecord', ' | TestWrapped:MissingUIHandler | Unhandled UI: Message CEM query close error | M-doc EDIT; T-mod R1 EDIT; Q-doc LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_ModifyRecordCatches_RefusedValue()
    begin
        Initialize();

        RunOwnDoc('none', 9, 'ModifyRecord', ' | TestValidation | Validation error for Field: Name,  Message = ''CEM table modify refused (Select Refresh to discard errors)'' | M-doc FAILMOD; T-mod R1 FAILMOD; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('OwnDocModalRun')]
    procedure DocRunModal_ModifyRecordCatches_EditOkPageModifyError()
    begin
        Initialize();

        RunOwnDoc('modrec', 5, 'ModifyRecord', ' | TestValidation | Validation error for Field: Name,  Message = ''CEM page modify error (Select Refresh to discard errors)'' | M-doc EDIT; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_AssertError()
    begin
        Initialize();

        RunDoc('none', 12, 1, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_TryFunction()
    begin
        Initialize();

        RunDoc('none', 12, 2, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_CodeunitRun()
    begin
        Initialize();

        RunDoc('none', 12, 5, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_JsonObjectReadFrom()
    begin
        Initialize();

        RunDoc('none', 12, 6, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_TestField()
    begin
        Initialize();

        RunDoc('none', 12, 10, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_JsonArrayReadFrom()
    begin
        Initialize();

        RunDoc('none', 12, 11, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_JsonTokenReadFrom()
    begin
        Initialize();

        RunDoc('none', 12, 12, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_DivisionByZero()
    begin
        Initialize();

        RunDoc('none', 12, 13, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_GetOfAMissingRow()
    begin
        Initialize();

        RunDoc('none', 12, 14, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_FieldError()
    begin
        Initialize();

        RunDoc('none', 12, 15, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_Evaluate()
    begin
        Initialize();

        RunDoc('none', 12, 16, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_TryFunctionTestField()
    begin
        Initialize();

        RunDoc('none', 12, 17, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_CodeunitRunTestField()
    begin
        Initialize();

        RunDoc('none', 12, 18, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_JsonObjectReadFromStream()
    begin
        Initialize();

        RunDoc('none', 12, 19, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,PlainRun')]
    procedure DocRunModal_LineRefusesOk_InANestedPageHandler()
    begin
        Initialize();

        RunDoc('none', 12, 20, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,PlainModal')]
    procedure DocRunModal_LineRefusesOk_InANestedModalHandler()
    begin
        Initialize();

        RunDoc('none', 12, 21, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,ConfirmCatches')]
    procedure DocRunModal_LineRefusesOk_InAConfirmHandler()
    begin
        Initialize();

        RunDoc('none', 12, 22, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches,MessageCatches')]
    procedure DocRunModal_LineRefusesOk_InAMessageHandler()
    begin
        Initialize();

        RunDoc('none', 12, 23, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_InASubscriber()
    begin
        Initialize();

        RunDoc('none', 12, 24, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_ByAnIsolatedEvent()
    begin
        Initialize();

        RunDoc('none', 12, 25, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_AfterAWrite()
    begin
        Initialize();

        RunDoc('none', 12, 30, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_InsideWithAWrite()
    begin
        Initialize();

        RunDoc('none', 12, 31, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_ThenAWrite()
    begin
        Initialize();

        RunDoc('none', 12, 32, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_TryFunctionThenAWrite()
    begin
        Initialize();

        RunDoc('none', 12, 33, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2');
    end;

    [Test]
    [HandlerFunctions('DocModalCatches')]
    procedure DocRunModal_LineRefusesOk_WriteCommitThenCatch()
    begin
        Initialize();

        RunDoc('none', 12, 34, 'None L-mod R1 1 -1; R1=start/ (1 rows) L1=1 L2=2 L9=9 | Dialog | returned | L-mod R1 1 -1; | R1=start/ (1 rows) L1=1 L2=2 L9=9');
    end;
}

codeunit 88302 "CEM Caught Publisher"
{
    [IntegrationEvent(false, false)]
    procedure OnCatch()
    begin
    end;

    [IntegrationEvent(false, false, true)]
    procedure OnRaise()
    begin
    end;
}

codeunit 88301 "CEM Caught Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CEM Caught Publisher", OnCatch, '', false, false)]
    local procedure CatchAnError()
    begin
        asserterror Error('CEM caught error');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CEM Caught Publisher", OnRaise, '', false, false)]
    local procedure RaiseAnError()
    begin
        Error('CEM caught error');
    end;
}

codeunit 88304 "CEM Caught Field"
{
    trigger OnRun()
    var
        Row: Record "CEM Row";
    begin
        Row.TestField(Note);
    end;
}

// What the triggers of page "CEM Caught Card" call: codeunit "CEM Cfg", after the one trigger a test names caught an error.
codeunit 88303 "CEM Caught Triggers"
{
    SingleInstance = true;

    var
        Cfg: Codeunit "CEM Cfg";
        Where: Text;

    procedure CatchIn(NewWhere: Text)
    begin
        Where := NewWhere;
    end;

    local procedure CatchAt(Here: Text)
    begin
        if Where = Here then
            asserterror Error('CEM caught error');
    end;

    procedure Query(Scope: Text; CloseAction: Action): Boolean
    begin
        CatchAt('QueryClose');
        exit(Cfg.Query(Scope, CloseAction));
    end;

    procedure Closed(Scope: Text)
    begin
        CatchAt('ClosePage');
        Cfg.Closed(Scope);
    end;

    procedure ModRec(Scope: Text; NameValue: Text)
    begin
        CatchAt('ModifyRecord');
        Cfg.ModRec(Scope, NameValue);
    end;

    procedure InsRec(Scope: Text; NameValue: Text)
    begin
        Cfg.InsRec(Scope, NameValue);
    end;
}

page 88305 "CEM Caught Card"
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
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Ref; Rec.Ref) { ApplicationArea = All; }
        }
    }

    var
        Cfg: Codeunit "CEM Caught Triggers";

    trigger OnModifyRecord(): Boolean
    begin
        Cfg.ModRec('card', Rec.Name);
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Cfg.InsRec('card', Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('card', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('card');
    end;
}

page 88307 "CEM Caught Doc"
{
    PageType = Document;
    SourceTable = "CEM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Update();
                    end;
                }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
            part(Lines; "CEM Lines Part")
            {
                ApplicationArea = All;
                SubPageLink = DocCode = field("Code");
            }
        }
        area(FactBoxes)
        {
            part(Info; "CEM Info Part")
            {
                ApplicationArea = All;
                SubPageLink = "Code" = field("Code");
            }
            part(Hidden; "CEM Info Part")
            {
                ApplicationArea = All;
                Visible = false;
                SubPageLink = "Code" = field("Code");
            }
            part(Extra; "CEM Info Part")
            {
                ApplicationArea = All;
                Visible = ExtraVisible;
            }
            systempart(RecordLinks; Links)
            {
                ApplicationArea = All;
                Visible = false;
            }
        }
    }

    var
        Cfg: Codeunit "CEM Caught Triggers";
        ExtraVisible: Boolean;

    trigger OnModifyRecord(): Boolean
    begin
        Cfg.ModRec('doc', Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('doc', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('doc');
    end;
}

page 88306 "CEM Caught Plain"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
}

table 88306 "CEM Caught Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Data; Blob) { }
    }
}
