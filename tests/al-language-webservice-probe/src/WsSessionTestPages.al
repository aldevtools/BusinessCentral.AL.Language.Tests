// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: LT WS Observer (codeunit 97890, WsObserver.al); LT WS Row (table 97880) and LT WS Card (page 97881) of
//   WsSessionDialogs.al; own objects page 97891, codeunits 97891 and 97899 (LT WS ...); table 130401 "Test Method Line" of
//   Microsoft's Test Runner app (read only).
// Probe: al-runner issue 8028 (the `--no-client` option, which stands for a web-service session): what TestPage calls and
//   handlers that take a TestPage do when Microsoft's test runner runs the test in a web-service session (codeunits 130450 /
//   130454 inside an ODataV4 unbound action, tests/al-language-webservice-runner), so the session has no client. Measured on
//   BC 27.5, 28.5 and 29.0 on Linux (local stacks of the CI leg), the same on all three, on a Card and a List page:
//   - TestPage.OpenView, OpenEdit and OpenNew end the test with "Unexpected CLR exception thrown.: System.NotSupportedException:
//     Specified method is not supported." (the first line; the next lines are the .NET stack). Neither asserterror, nor a
//     TryFunction, nor Codeunit.Run of a codeunit that opens the TestPage catches it: the test fails.
//   - TestPage.Trap returns without an error; the Page.Run of the trapped page then ends the test with the same exception.
//   - A bound ModalPageHandler (Page.RunModal) or PageHandler (Page.Run) that takes a TestPage of the page is not called: the
//     Page.RunModal / Page.Run ends the test with the same exception.
//   - A TestPage variable that is declared (local or global) and never opened does not stop the test. Close and a field's
//     Value on it fail with "The TestPage is not open." (code TestPageNotOpened), and asserterror catches that.
// How the failing cells are asserted: each test named *_FailsOnPurpose holds one cell and fails on BC; the reader test after
//   them (Reader_Card, Reader_List) reads what Microsoft's test runner recorded for it in table "Test Method Line" (Result and
//   the first line of the error) and asserts it, and asserts that no handler ran. .github/scripts/run-webservice-tests.sh
//   does not count a failure of a *_FailsOnPurpose test; the JUnit keeps it as a failure (that is BC's answer).
// Control (a session with a client): the same calls pass in every other corpus leg, for example the TestPage opens, Trap and
//   page handlers of tests/al-language/pages/. A standalone copy of these cells, run in a session with a client on BC 28.5:
//   every call returns and every handler runs.
// Measured, not asserted here (the same on 27.5, 28.5 and 29.0 in the web-service session, standalone copy): asserterror
//   around TestPage.Trap fails with "An error was expected inside an ASSERTERROR statement." (Trap does not raise); running a
//   TestRunner codeunit from a test fails with "You cannot nest the execution of test codeunits." (so a test cannot run these
//   cells itself and read the result).
// How to run: as WsSessionDialogs.al (job "BC WebService" of ci.yml).
// BC versions: 27, 28, 29

page 97891 "LT WS List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT WS Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

// Opens a TestPage of the card in OnRun: the Codeunit.Run cell of codeunit 97891.
codeunit 97899 "LT WS TestPage Opener"
{
    trigger OnRun()
    var
        P: TestPage "LT WS Card";
    begin
        P.OpenView();
        P.Close();
    end;
}

codeunit 97891 "LT WS TestPage Cells"
{
    Subtype = Test;

    var
        // Declared and never opened: every test of this codeunit runs with it.
        NeverOpened: TestPage "LT WS Card";
        Seen: Text;

    [Test]
    procedure Card_OpenView_FailsOnPurpose()
    var
        P: TestPage "LT WS Card";
    begin
        P.OpenView();
    end;

    [Test]
    procedure Card_OpenEdit_FailsOnPurpose()
    var
        P: TestPage "LT WS Card";
    begin
        P.OpenEdit();
    end;

    [Test]
    procedure Card_OpenNew_FailsOnPurpose()
    var
        P: TestPage "LT WS Card";
    begin
        P.OpenNew();
    end;

    [Test]
    procedure Card_OpenViewInAsserterror_FailsOnPurpose()
    var
        P: TestPage "LT WS Card";
    begin
        asserterror P.OpenView();
    end;

    [Test]
    procedure Card_OpenViewInTryFunction_FailsOnPurpose()
    begin
        if TryOpenCard() then;
    end;

    [Test]
    procedure Card_OpenViewInCodeunitRun_FailsOnPurpose()
    begin
        if Codeunit.Run(Codeunit::"LT WS TestPage Opener") then;
    end;

    [Test]
    procedure Card_TrapThenPageRun_FailsOnPurpose()
    var
        P: TestPage "LT WS Card";
    begin
        P.Trap();
        Page.Run(Page::"LT WS Card");
    end;

    [Test]
    [HandlerFunctions('OnModalCard')]
    procedure Card_ModalPageHandler_FailsOnPurpose()
    begin
        Page.RunModal(Page::"LT WS Card");
    end;

    [Test]
    [HandlerFunctions('OnPageCard')]
    procedure Card_PageHandler_FailsOnPurpose()
    begin
        Page.Run(Page::"LT WS Card");
    end;

    [Test]
    procedure List_OpenView_FailsOnPurpose()
    var
        P: TestPage "LT WS List";
    begin
        P.OpenView();
    end;

    [Test]
    procedure List_OpenEdit_FailsOnPurpose()
    var
        P: TestPage "LT WS List";
    begin
        P.OpenEdit();
    end;

    [Test]
    procedure List_OpenNew_FailsOnPurpose()
    var
        P: TestPage "LT WS List";
    begin
        P.OpenNew();
    end;

    [Test]
    procedure List_TrapThenPageRun_FailsOnPurpose()
    var
        P: TestPage "LT WS List";
    begin
        P.Trap();
        Page.Run(Page::"LT WS List");
    end;

    [Test]
    [HandlerFunctions('OnModalList')]
    procedure List_ModalPageHandler_FailsOnPurpose()
    begin
        Page.RunModal(Page::"LT WS List");
    end;

    [Test]
    [HandlerFunctions('OnPageList')]
    procedure List_PageHandler_FailsOnPurpose()
    begin
        Page.Run(Page::"LT WS List");
    end;

    [Test]
    procedure Reader_Card()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Observer.Observe('openview', Recorded('Card_OpenView_FailsOnPurpose'));
        Observer.Observe('openedit', Recorded('Card_OpenEdit_FailsOnPurpose'));
        Observer.Observe('opennew', Recorded('Card_OpenNew_FailsOnPurpose'));
        Observer.Observe('openview in asserterror', Recorded('Card_OpenViewInAsserterror_FailsOnPurpose'));
        Observer.Observe('openview in tryfunction', Recorded('Card_OpenViewInTryFunction_FailsOnPurpose'));
        Observer.Observe('openview in codeunit.run', Recorded('Card_OpenViewInCodeunitRun_FailsOnPurpose'));
        Observer.Observe('trap then page.run', Recorded('Card_TrapThenPageRun_FailsOnPurpose'));
        Observer.Observe('modalpagehandler', Recorded('Card_ModalPageHandler_FailsOnPurpose'));
        Observer.Observe('pagehandler', Recorded('Card_PageHandler_FailsOnPurpose'));
        Observer.Observe('handlers run', HandlersRun('card'));
        Observer.Expect('openview', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('openedit', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('opennew', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('openview in asserterror', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('openview in tryfunction', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('openview in codeunit.run', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('trap then page.run', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('modalpagehandler', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('pagehandler', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('handlers run', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Reader_List()
    var
        Observer: Codeunit "LT WS Observer";
    begin
        Observer.Observe('openview', Recorded('List_OpenView_FailsOnPurpose'));
        Observer.Observe('openedit', Recorded('List_OpenEdit_FailsOnPurpose'));
        Observer.Observe('opennew', Recorded('List_OpenNew_FailsOnPurpose'));
        Observer.Observe('trap then page.run', Recorded('List_TrapThenPageRun_FailsOnPurpose'));
        Observer.Observe('modalpagehandler', Recorded('List_ModalPageHandler_FailsOnPurpose'));
        Observer.Observe('pagehandler', Recorded('List_PageHandler_FailsOnPurpose'));
        Observer.Observe('handlers run', HandlersRun('list'));
        Observer.Expect('openview', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('openedit', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('opennew', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('trap then page.run', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('modalpagehandler', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('pagehandler', 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.');
        Observer.Expect('handlers run', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Trap_Returns()
    var
        Observer: Codeunit "LT WS Observer";
        P: TestPage "LT WS Card";
    begin
        P.Trap();
        Observer.Observe('trap', 'returned');
        Observer.Expect('trap', 'returned');
        Observer.Verify();
    end;

    [Test]
    procedure List_Trap_Returns()
    var
        Observer: Codeunit "LT WS Observer";
        P: TestPage "LT WS List";
    begin
        P.Trap();
        Observer.Observe('trap', 'returned');
        Observer.Expect('trap', 'returned');
        Observer.Verify();
    end;

    [Test]
    procedure Declared_NeverOpened_TestRuns()
    var
        Observer: Codeunit "LT WS Observer";
        P: TestPage "LT WS List";
    begin
        Observer.Observe('test body', 'ran');
        Observer.Expect('test body', 'ran');
        Observer.Verify();
    end;

    [Test]
    procedure NotOpened_CloseAndValue()
    var
        Observer: Codeunit "LT WS Observer";
        P: TestPage "LT WS Card";
    begin
        asserterror P.Close();
        Observer.ObserveError('close');
        asserterror Observer.Observe('value', P.No.Value());
        Observer.ObserveError('value');
        asserterror NeverOpened.Close();
        Observer.ObserveError('global close');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('value|text', 'The TestPage is not open.');
        Observer.Expect('value|code', 'TestPageNotOpened');
        Observer.Expect('global close|text', 'The TestPage is not open.');
        Observer.Expect('global close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    // What Microsoft's test runner recorded for the test method Method of this codeunit: Result, then the first line of the
    // error text (the lines after it are the .NET stack).
    local procedure Recorded(Method: Text): Text
    var
        TestMethodLine: Record "Test Method Line";
        ErrorStream: InStream;
        FirstLine: Text;
    begin
        TestMethodLine.SetRange("Test Codeunit", Codeunit::"LT WS TestPage Cells");
        TestMethodLine.SetRange("Line Type", TestMethodLine."Line Type"::"Function");
        TestMethodLine.SetRange(Name, Method);
        if not TestMethodLine.FindLast() then
            exit('no line');
        TestMethodLine.CalcFields("Error Message");
        if TestMethodLine."Error Message".HasValue() then begin
            TestMethodLine."Error Message".CreateInStream(ErrorStream, TextEncoding::UTF16);
            ErrorStream.ReadText(FirstLine);
        end;
        exit(Format(TestMethodLine.Result) + ': ' + FirstLine);
    end;

    local procedure HandlersRun(Prefix: Text): Text
    var
        Parts: List of [Text];
        Part: Text;
        Result: Text;
    begin
        Parts := Seen.Split(';');
        foreach Part in Parts do
            if Part.StartsWith(Prefix) then
                Result += Part + ';';
        if Result = '' then
            exit('none');
        exit(Result);
    end;

    [TryFunction]
    local procedure TryOpenCard()
    var
        P: TestPage "LT WS Card";
    begin
        P.OpenView();
        P.Close();
    end;

    [ModalPageHandler]
    procedure OnModalCard(var P: TestPage "LT WS Card")
    begin
        Seen += 'card modal;';
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure OnPageCard(var P: TestPage "LT WS Card")
    begin
        Seen += 'card page;';
        P.Close();
    end;

    [ModalPageHandler]
    procedure OnModalList(var P: TestPage "LT WS List")
    begin
        Seen += 'list modal;';
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure OnPageList(var P: TestPage "LT WS List")
    begin
        Seen += 'list page;';
        P.Close();
    end;
}
