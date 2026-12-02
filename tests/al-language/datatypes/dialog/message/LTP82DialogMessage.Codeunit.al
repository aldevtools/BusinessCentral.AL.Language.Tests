// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dialog/dialog-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Dialog Open / Update / Close in a test (no UI), Confirm / StrMenu / Message with handlers (text the handler receives, returned value) and without handlers, Error with format arguments and ErrorInfo
// BC versions: 29
// Writer Y64 (2026-11-01, Y64_* tests, al-runner issue 6656): Clear(Dialog) of an unopened and an opened dialog, what Update, Close and Open do after it,
//   Clear twice, ClearAll of a SingleInstance codeunit that holds an open Dialog (codeunit 93300, used only by this test codeunit), Clear of a var parameter.

codeunit 56471 "LT P82 Dialog Message"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        ConfirmAnswer: Boolean;
        MenuAnswer: Integer;

    [MessageHandler]
    procedure MessageObserver(Message: Text[1024])
    begin
        Observer.Observe('message', Message);
    end;

    [Test]
    [HandlerFunctions('MessageObserver')]
    procedure Message_WithHandler()
    begin
        Message('Hello %1 and %2', 'world', 5);
        Observer.Expect('message', 'Hello world and 5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MessageObserver')]
    procedure Message_TwoMessages_TwoCalls()
    begin
        Message('first');
        Message('second');
        Observer.Expect('message', 'first');
        Observer.Expect('message', 'second');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MessageObserver')]
    procedure Message_FormatCharacters()
    begin
        Message('100% sure %1', 'x');
        Observer.Expect('message', '100% sure x');
        Observer.Verify();
    end;

    [Test]
    procedure Message_WithoutHandler()
    begin
        asserterror Message('No handler message');
        Observer.ObserveError('message');
        asserterror Message('No handler %1', 'x');
        Observer.ObserveError('message-with-args');
        Observer.Expect('message|text', 'Unhandled UI: Message No handler message');
        Observer.Expect('message|code', 'MissingUIHandler');
        Observer.Expect('message-with-args|text', 'Unhandled UI: Message No handler x');
        Observer.Expect('message-with-args|code', 'MissingUIHandler');
        Observer.Verify();
    end;
}
