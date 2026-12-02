// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dialog/dialog-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Dialog Open / Update / Close in a test (no UI), Confirm / StrMenu / Message with handlers (text the handler receives, returned value) and without handlers, Error with format arguments and ErrorInfo
// BC versions: 29
// Writer Y64 (2026-11-01, Y64_* tests, al-runner issue 6656): Clear(Dialog) of an unopened and an opened dialog, what Update, Close and Open do after it,
//   Clear twice, ClearAll of a SingleInstance codeunit that holds an open Dialog (codeunit 93300, used only by this test codeunit), Clear of a var parameter.

codeunit 56474 "LT P82 Dialog Open"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        ConfirmAnswer: Boolean;
        MenuAnswer: Integer;

    [Test]
    procedure Dialog_Open_Update_Close()
    var
        Dlg: Dialog;
    begin
        Dlg.Open('Working #1###### and @2@@@@@@@@');
        Observer.Observe('open', 'ok');
        Dlg.Update(1, 'text');
        Observer.Observe('update-text', 'ok');
        Dlg.Update(1, 42);
        Observer.Observe('update-integer', 'ok');
        Dlg.Update(2, 5000);
        Observer.Observe('update-progress', 'ok');
        Dlg.Update(2, 10000);
        Observer.Observe('update-progress-full', 'ok');
        Dlg.Update(1, 1.5);
        Observer.Observe('update-decimal', 'ok');
        Dlg.Update(1, Today());
        Observer.Observe('update-date-no-error', 'ok');
        Dlg.Close();
        Observer.Observe('close', 'ok');
        Observer.Expect('open', 'ok');
        Observer.Expect('update-text', 'ok');
        Observer.Expect('update-integer', 'ok');
        Observer.Expect('update-progress', 'ok');
        Observer.Expect('update-progress-full', 'ok');
        Observer.Expect('update-decimal', 'ok');
        Observer.Expect('update-date-no-error', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;
}
