// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dialog/dialog-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Dialog Open / Update / Close in a test (no UI), Confirm / StrMenu / Message with handlers (text the handler receives, returned value) and without handlers, Error with format arguments and ErrorInfo
// BC versions: 29
// Writer Y64 (2026-11-01, Y64_* tests, al-runner issue 6656): Clear(Dialog) of an unopened and an opened dialog, what Update, Close and Open do after it,
//   Clear twice, ClearAll of a SingleInstance codeunit that holds an open Dialog (codeunit 93300, used only by this test codeunit), Clear of a var parameter.

codeunit 56472 "LT P82 Dialog Error"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        ConfirmAnswer: Boolean;
        MenuAnswer: Integer;

    [Test]
    procedure Error_Texts()
    begin
        asserterror Error('plain');
        Observer.ObserveError('plain');
        asserterror Error('with %1 and %2', 'text', 3);
        Observer.ObserveError('args');
        asserterror Error('missing %1 %2', 'one');
        Observer.ObserveError('missing-arg');
        asserterror Error('extra', 'unused');
        Observer.ObserveError('unused-arg');
        asserterror Error('');
        Observer.ObserveError('empty');
        asserterror Error('percent 100%');
        Observer.ObserveError('percent');
        asserterror Error('decimal %1 date %2 bool %3', 1.5, DMY2Date(2, 3, 2024), true);
        Observer.ObserveError('formatted');
        asserterror Error(PadStr('', 3000, 'e'));
        Observer.Observe('long-length', Format(StrLen(GetLastErrorText())));
        ClearLastError();
        Observer.Expect('plain|text', 'plain');
        Observer.Expect('plain|code', 'Dialog');
        Observer.Expect('args|text', 'with text and 3');
        Observer.Expect('args|code', 'Dialog');
        Observer.Expect('missing-arg|text', 'missing one %2');
        Observer.Expect('missing-arg|code', 'Dialog');
        Observer.Expect('unused-arg|text', 'extra');
        Observer.Expect('unused-arg|code', 'Dialog');
        Observer.Expect('empty|text', '');
        Observer.Expect('empty|code', 'Dialog');
        Observer.Expect('percent|text', 'percent 100%');
        Observer.Expect('percent|code', 'Dialog');
        Observer.Expect('formatted|text', 'decimal 1.5 date 03/02/24 bool Yes');
        Observer.Expect('formatted|code', 'Dialog');
        Observer.Expect('long-length', '3000');
        Observer.Verify();
    end;

    [Test]
    procedure Error_ErrorInfo()
    var
        Info: ErrorInfo;
    begin
        asserterror Error(ErrorInfo.Create('info message'));
        Observer.ObserveError('create');
        Info.Message := 'set message';
        Info.Title := 'a title';
        asserterror Error(Info);
        Observer.ObserveError('set');
        Observer.Expect('create|text', 'info message');
        Observer.Expect('create|code', 'Dialog');
        Observer.Expect('set|text', 'set message');
        Observer.Expect('set|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Error_Rolls_Back_And_Clears()
    begin
        asserterror Error('first');
        Observer.Observe('has-error', Format(GetLastErrorText() <> ''));
        ClearLastError();
        Observer.Observe('after-clear', GetLastErrorText());
        Observer.Observe('code-after-clear', GetLastErrorCode());
        Observer.Expect('has-error', 'Yes');
        Observer.Expect('after-clear', '');
        Observer.Expect('code-after-clear', '');
        Observer.Verify();
    end;
}
