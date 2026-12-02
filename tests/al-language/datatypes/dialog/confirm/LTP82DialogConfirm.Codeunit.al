// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dialog/dialog-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Dialog Open / Update / Close in a test (no UI), Confirm / StrMenu / Message with handlers (text the handler receives, returned value) and without handlers, Error with format arguments and ErrorInfo
// BC versions: 29
// Writer Y64 (2026-11-01, Y64_* tests, al-runner issue 6656): Clear(Dialog) of an unopened and an opened dialog, what Update, Close and Open do after it,
//   Clear twice, ClearAll of a SingleInstance codeunit that holds an open Dialog (codeunit 93300, used only by this test codeunit), Clear of a var parameter.

codeunit 56470 "LT P82 Dialog Confirm"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        ConfirmAnswer: Boolean;
        MenuAnswer: Integer;

    [ConfirmHandler]
    procedure ConfirmAnswerHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Observer.Observe('question', Question);
        Reply := ConfirmAnswer;
    end;

    [Test]
    [HandlerFunctions('ConfirmAnswerHandler')]
    procedure Confirm_WithHandler_True()
    var
        Result: Boolean;
    begin
        ConfirmAnswer := true;
        Result := Confirm('Proceed with %1 and %2?', false, 'one', 2);
        Observer.Observe('result', Format(Result));
        Observer.Expect('question', 'Proceed with %1 and %2?');
        Observer.Expect('result', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmAnswerHandler')]
    procedure Confirm_WithHandler_False_DefaultTrue()
    var
        Result: Boolean;
    begin
        ConfirmAnswer := false;
        Result := Confirm('Default true?', true);
        Observer.Observe('result', Format(Result));
        Observer.Expect('question', 'Default true?');
        Observer.Expect('result', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmAnswerHandler')]
    procedure Confirm_QuestionOnly()
    var
        Result: Boolean;
    begin
        ConfirmAnswer := true;
        Result := Confirm('Plain question');
        Observer.Observe('result', Format(Result));
        Observer.Expect('question', 'Plain question');
        Observer.Expect('result', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmAnswerHandler')]
    procedure Confirm_EmptyAndLongQuestion()
    var
        Result: Boolean;
        Long: Text;
    begin
        ConfirmAnswer := true;
        Result := Confirm('');
        Observer.Observe('empty-result', Format(Result));
        Long := PadStr('', 1100, 'x');
        asserterror Result := Confirm(Long);
        Observer.ObserveError('af163');
        Observer.Observe('long-result', Format(Result));
        Observer.Expect('question', '');
        Observer.Expect('empty-result', 'Yes');
        Observer.Expect('af163|text', 'The length of the string is 1100, but it must be less than or equal to 1024 characters. Value: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx...');
        Observer.Expect('af163|code', 'StringLengthExceeded');
        Observer.Expect('long-result', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Confirm_WithoutHandler()
    var
        Answer: Boolean;
    begin
        asserterror Answer := Confirm('No handler question');
        Observer.ObserveError('confirm');
        asserterror Answer := Confirm('No handler %1', true, 'again');
        Observer.ObserveError('confirm-with-args');
        Observer.Expect('confirm|text', 'Unhandled UI: Confirm No handler question');
        Observer.Expect('confirm|code', 'MissingUIHandler');
        Observer.Expect('confirm-with-args|text', 'Unhandled UI: Confirm No handler %1');
        Observer.Expect('confirm-with-args|code', 'MissingUIHandler');
        Observer.Verify();
    end;
}
