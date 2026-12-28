// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects in ModalCloseRoutesFixtures.al (names start with LT MXR)
// Area: the order of OnQueryClosePage and OnClosePage of a host with a source table and its parts, on the close routes that
//   codeunits 75625 and 75626 (modal handler close) do not cover: TestPage.Close, TestPage.OK, Page.Run with a PageHandler, a page
//   left open at the end of a test, a FactBox part beside a content part, one part page used twice, a part that refuses the close.
//   Control_ModalOk repeats a known cell of codeunit 75625.
// Probe: from al-runner issue 11616.
// What BC did (identical on 27.5, 28.5 and 29.0 in every cell):
//   - Every route asks the parts last declared first, then the host, and closes them in the same order (two or three content parts,
//     the same part page twice, a content part before a FactBox part).
//   - A FactBox part declared BEFORE the content part is asked and closed BEFORE it (1P, 2P): content parts come first in the
//     layout whatever the declaration order, and the walk goes from the end of the layout.
//   - TestPage.Close, TestPage.OK, a PageHandler run of Page.Run and a page left open at the end of a test give the host close
//     action OK.
//   - A part that refuses the close ends the walk after its own events; TestPage.Close and TestPage.OK raise no error. A refused
//     modal OK runs the walk twice and the action is None.
//   - TestPage.Cancel is not found on a Card opened with OpenEdit (not asserted here).
// Measured on 28.5 only, on parts whose OnQueryClosePageEvent subscriber or trigger raises, asks or refused:
//   - After a refused Close or OK the last error is FormCloseNotAllowed; a refused Close leaves the page not open, a
//     refused OK leaves it open.
//   - A part's subscribers run after its trigger refused, and their dialogs reach the handlers.
//   - An error of a part's trigger or subscriber is shown as a message, so without a MessageHandler the test gets
//     "Unhandled UI: Message <text>"; an unhandled Confirm of a subscriber comes out as it is. The walk ends at that part.
// BC versions: 27, 28, 29
codeunit 87017 "LT MXR Close Routes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Setup(RefuseSet: Text; VetoSet: Text)
    var
        Row: Record "LT MXR Row";
        Hdr: Record "LT MXR Hdr";
        T: Codeunit "LT MXR Trace";
    begin
        Hdr.DeleteAll();
        Hdr.Id := 'H1';
        Hdr.Insert();
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Insert();
        Row."No." := 'B';
        Row.Insert();
        Commit();
        T.Reset(RefuseSet, VetoSet);
    end;

    [Test]
    [HandlerFunctions('ModalOkHC')]
    procedure Control_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HC";
    begin
        Setup('', '');
        Observer.Observe('act', Format(P.RunModal(), 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    // The same Card with a source table: the trigger of the last declared part (2P) answers false.
    [Test]
    [HandlerFunctions('ModalOkHC')]
    procedure RefuseLastPartNoSub_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HC";
    begin
        Setup('2P', '');
        Observer.Observe('act', Format(P.RunModal(), 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', '2P.q(None)|2P.q(None)');
        Observer.Verify();
    end;

    // The trigger of the first declared part (1P) answers false.
    [Test]
    [HandlerFunctions('ModalOkHC')]
    procedure RefuseFirstPartNoSub_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HC";
    begin
        Setup('1P', '');
        Observer.Observe('act', Format(P.RunModal(), 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'None');
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|2P.q(None)|1P.q(None)');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenView_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenView();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenNew();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HD";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HL";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HL";
    begin
        Setup('', '');
        P.OpenView();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_OpenEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HP";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_OpenEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HW";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenEdit_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.OK().Invoke();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenView_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenView();
        T.Reset('', '');
        P.OK().Invoke();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenEdit_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HL";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.OK().Invoke();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure List_OpenView_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HL";
    begin
        Setup('', '');
        P.OpenView();
        T.Reset('', '');
        P.OK().Invoke();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunOkHC')]
    procedure Card_PageRun_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HC";
    begin
        Setup('', '');
        P.Run();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunCloseHC')]
    procedure Card_PageRun_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HC";
    begin
        Setup('', '');
        P.Run();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunNoneHC')]
    procedure Card_PageRun_HandlerReturns()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HC";
    begin
        Setup('', '');
        P.Run();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunOkHL')]
    procedure List_PageRun_Ok()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HL";
    begin
        Setup('', '');
        P.Run();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunCloseHL')]
    procedure List_PageRun_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HL";
    begin
        Setup('', '');
        P.Run();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunNoneHL')]
    procedure List_PageRun_HandlerReturns()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HL";
    begin
        Setup('', '');
        P.Run();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    // Each pair: the first test leaves the page open, the next test reads the log without resetting it.
    [Test]
    procedure LeftCard_1_Open()
    var
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenEdit();
        ResetTrace();
    end;

    [Test]
    procedure LeftCard_2_Read()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
    begin
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure LeftCardView_1_Open()
    var
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenView();
        ResetTrace();
    end;

    [Test]
    procedure LeftCardView_2_Read()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
    begin
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure LeftList_1_Open()
    var
        P: TestPage "LT MXR HL";
    begin
        Setup('', '');
        P.OpenEdit();
        ResetTrace();
    end;

    [Test]
    procedure LeftList_2_Read()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
    begin
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    local procedure ResetTrace()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Reset('', '');
    end;

    [Test]
    [HandlerFunctions('ModalOkHF')]
    procedure FactBoxLast_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HF";
    begin
        Setup('', '');
        Observer.Observe('act', Format(P.RunModal(), 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure FactBoxLast_OpenEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HF";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '2P.q(None)|1P.q(None)|H.q(OK)|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalOkHG')]
    procedure FactBoxFirst_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HG";
    begin
        Setup('', '');
        Observer.Observe('act', Format(P.RunModal(), 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', '1P.q(None)|2P.q(None)|H.q(OK)|1P.c|2P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure FactBoxFirst_OpenEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HG";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '1P.q(None)|2P.q(None)|H.q(OK)|1P.c|2P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeParts_OpenEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR H3";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', '3P.q(None)|2P.q(None)|1P.q(None)|H.q(OK)|3P.c|2P.c|1P.c|H.c');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalOkHK')]
    procedure SamePartTwice_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: Page "LT MXR HK";
    begin
        Setup('', '');
        Observer.Observe('act', Format(P.RunModal(), 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('act', 'OK');
        Observer.Expect('trace', 'KB.q(None)|KA.q(None)|H.q(OK)|KB.c|KA.c|H.c');
        Observer.Verify();
    end;

    [Test]
    procedure SamePartTwice_OpenEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HK";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '');
        P.Close();
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('trace', 'KB.q(None)|KA.q(None)|H.q(OK)|KB.c|KA.c|H.c');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalOkHV')]
    procedure RefuseTrigger2_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModalVeto(Observer, '2V', '');
        Observer.Expect('run', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|2V.q(None)|2V.qe(Yes)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalOkHV')]
    procedure RefuseTrigger1_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModalVeto(Observer, '1V', '');
        Observer.Expect('run', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)|2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalOkHV')]
    procedure VetoSubscriber2_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModalVeto(Observer, '', '2V');
        Observer.Expect('run', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|2V.q(None)|2V.qe(Yes)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalOkHV')]
    procedure VetoSubscriber1_ModalOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModalVeto(Observer, '', '1V');
        Observer.Expect('run', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)|2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
        Observer.Verify();
    end;

    local procedure ModalVeto(var Observer: Codeunit "Probe Observer"; RefuseSet: Text; VetoSet: Text)
    var
        T: Codeunit "LT MXR Trace";
    begin
        Setup(RefuseSet, VetoSet);
        if TryRunVeto() then
            Observer.Observe('run', 'returned')
        else
            Observer.Observe('run', GetLastErrorText());
        Observer.Observe('trace', T.GetTrace());
    end;

    [TryFunction]
    local procedure TryRunVeto()
    var
        P: Page "LT MXR HV";
    begin
        P.RunModal();
    end;

    [Test]
    procedure RefuseTrigger2_Close()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseVeto(Observer, '2V', '', false);
        Observer.Expect('close', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)');
        Observer.Verify();
    end;

    [Test]
    procedure RefuseTrigger1_Close()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseVeto(Observer, '1V', '', false);
        Observer.Expect('close', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
        Observer.Verify();
    end;

    [Test]
    procedure VetoSubscriber2_Close()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseVeto(Observer, '', '2V', false);
        Observer.Expect('close', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)');
        Observer.Verify();
    end;

    [Test]
    procedure VetoSubscriber1_Close()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseVeto(Observer, '', '1V', false);
        Observer.Expect('close', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
        Observer.Verify();
    end;

    [Test]
    procedure RefuseTrigger1_Ok()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseVeto(Observer, '1V', '', true);
        Observer.Expect('close', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
        Observer.Verify();
    end;

    [Test]
    procedure VetoSubscriber1_Ok()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CloseVeto(Observer, '', '1V', true);
        Observer.Expect('close', 'returned');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
        Observer.Verify();
    end;

    local procedure CloseVeto(var Observer: Codeunit "Probe Observer"; RefuseSet: Text; VetoSet: Text; UseOk: Boolean)
    var
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HV";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset(RefuseSet, VetoSet);
        if TryClose(P, UseOk) then
            Observer.Observe('close', 'returned')
        else
            Observer.Observe('close', GetLastErrorText());
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "LT MXR HV"; UseOk: Boolean)
    begin
        if UseOk then
            P.OK().Invoke()
        else
            P.Close();
    end;

    [Test]
    procedure RefusedClose_LastError()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HV";
    begin
        OpenHV(P, '1V', '', '');
        P.Close();
        ObserveLastError(Observer);
        Observer.Observe('trace', T.GetTrace());
        asserterror P.Close();
        Observer.Observe('second code', GetLastErrorCode());
        T.Reset('', '');
        Observer.Expect('code', 'FormCloseNotAllowed');
        Observer.Expect('text', 'The page cannot be closed at this time.');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
        Observer.Expect('second code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure RefusedOk_LastError()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HV";
    begin
        OpenHV(P, '1V', '', '');
        P.OK().Invoke();
        ObserveLastError(Observer);
        // The page stays open: this Close asks the parts again and closes it.
        T.Reset('', '');
        P.Close();
        Observer.Expect('code', 'FormCloseNotAllowed');
        Observer.Expect('text', 'The page cannot be closed at this time.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TraceConfirm')]
    procedure SubscriberConfirm_AfterRefusingTrigger()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HV";
    begin
        OpenHV(P, '1V', '', 'confirm');
        P.Close();
        ObserveLastError(Observer);
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
        Observer.Expect('code', 'FormCloseNotAllowed');
        Observer.Expect('text', 'The page cannot be closed at this time.');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)|confirm:SUBQ|answer=Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TraceMessage')]
    procedure SubscriberRaises_MessageHandler()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HV";
    begin
        OpenHV(P, '', '', 'error');
        P.Close();
        ObserveLastError(Observer);
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
        Observer.Expect('code', 'Dialog');
        Observer.Expect('text', 'SUBERR');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)|message:SUBERR');
        Observer.Verify();
    end;

    [Test]
    procedure SubscriberRaises_Close_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT MXR HV";
    begin
        OpenHV(P, '', '', 'error');
        asserterror P.Close();
        VerifyUnhandled(Observer, 'MissingUIHandler', 'Unhandled UI: Message SUBERR', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
    end;

    [Test]
    procedure SubscriberRaises_Ok_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT MXR HV";
    begin
        OpenHV(P, '', '', 'error');
        asserterror P.OK().Invoke();
        VerifyUnhandled(Observer, 'TestWrapped:MissingUIHandler', 'Unhandled UI: Message SUBERR', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
    end;

    [Test]
    procedure SubscriberConfirm_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT MXR HV";
    begin
        OpenHV(P, '', '', 'confirm');
        asserterror P.Close();
        VerifyUnhandled(Observer, 'TestWrapped', 'Unhandled UI: Confirm SUBQ', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
    end;

    [Test]
    [HandlerFunctions('ModalOkHV')]
    procedure SubscriberConfirm_Modal_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
    begin
        Setup('', '');
        T.SetMode('confirm');
        asserterror RunHV();
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
        Observer.Expect('text', 'Unhandled UI: Confirm SUBQ');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TraceMessage')]
    procedure TriggerRaises_MessageHandler()
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HV";
    begin
        OpenHV(P, '', '', 'trigger-error');
        P.Close();
        ObserveLastError(Observer);
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
        Observer.Expect('code', 'Dialog');
        Observer.Expect('text', 'TRIGERR');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1V.q(None)|message:TRIGERR');
        Observer.Verify();
    end;

    [Test]
    procedure TriggerRaises_Close_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT MXR HV";
    begin
        OpenHV(P, '', '', 'trigger-error');
        asserterror P.Close();
        VerifyUnhandled(Observer, 'MissingUIHandler', 'Unhandled UI: Message TRIGERR', '2V.q(None)|2V.qe(Yes)|1V.q(None)');
    end;

    // A refusing CardPart (host HA) and a refusing part in the FactBoxes area (host HB). Measured on 28.5 only.
    [Test]
    procedure RefuseCardPart_Close()
    begin
        CardPartVeto('1C', '', false);
    end;

    [Test]
    procedure VetoCardPart_Close()
    begin
        CardPartVeto('', '1C', false);
    end;

    [Test]
    procedure RefuseCardPart_Ok()
    begin
        CardPartVeto('1C', '', true);
    end;

    [Test]
    [HandlerFunctions('ModalOkHA')]
    procedure RefuseCardPart_ModalOk()
    begin
        CardPartModalVeto('1C', '');
    end;

    [Test]
    [HandlerFunctions('ModalOkHA')]
    procedure VetoCardPart_ModalOk()
    begin
        CardPartModalVeto('', '1C');
    end;

    [Test]
    procedure RefuseFactBox_Close()
    begin
        FactBoxVeto('1V', '', false);
    end;

    [Test]
    procedure VetoFactBox_Close()
    begin
        FactBoxVeto('', '1V', false);
    end;

    [Test]
    procedure RefuseFactBox_Ok()
    begin
        FactBoxVeto('1V', '', true);
    end;

    [Test]
    [HandlerFunctions('ModalOkHB')]
    procedure RefuseFactBox_ModalOk()
    begin
        FactBoxModalVeto('1V', '');
    end;

    [Test]
    [HandlerFunctions('ModalOkHB')]
    procedure VetoFactBox_ModalOk()
    begin
        FactBoxModalVeto('', '1V');
    end;

    local procedure CardPartVeto(RefuseSet: Text; VetoSet: Text; UseOk: Boolean)
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HA";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset(RefuseSet, VetoSet);
        ClearLastError();
        if UseOk then
            P.OK().Invoke()
        else
            P.Close();
        ObserveLastError(Observer);
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
        VerifyRefused(Observer, '2V.q(None)|2V.qe(Yes)|1C.q(None)|1C.qe(Yes)');
    end;

    local procedure FactBoxVeto(RefuseSet: Text; VetoSet: Text; UseOk: Boolean)
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HB";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset(RefuseSet, VetoSet);
        ClearLastError();
        if UseOk then
            P.OK().Invoke()
        else
            P.Close();
        ObserveLastError(Observer);
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
        VerifyRefused(Observer, '1V.q(None)|1V.qe(Yes)');
    end;

    local procedure VerifyRefused(var Observer: Codeunit "Probe Observer"; Trace: Text)
    begin
        Observer.Expect('code', 'FormCloseNotAllowed');
        Observer.Expect('text', 'The page cannot be closed at this time.');
        Observer.Expect('trace', Trace);
        Observer.Verify();
    end;

    local procedure CardPartModalVeto(RefuseSet: Text; VetoSet: Text)
    var
        P: Page "LT MXR HA";
        T: Codeunit "LT MXR Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(RefuseSet, VetoSet);
        Observer.Observe('action', Format(P.RunModal(), 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('action', 'None');
        Observer.Expect('trace', '2V.q(None)|2V.qe(Yes)|1C.q(None)|1C.qe(Yes)|2V.q(None)|2V.qe(Yes)|1C.q(None)|1C.qe(Yes)');
        Observer.Verify();
    end;

    local procedure FactBoxModalVeto(RefuseSet: Text; VetoSet: Text)
    var
        P: Page "LT MXR HB";
        T: Codeunit "LT MXR Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(RefuseSet, VetoSet);
        Observer.Observe('action', Format(P.RunModal(), 0, 9));
        Observer.Observe('trace', T.GetTrace());
        Observer.Expect('action', 'None');
        Observer.Expect('trace', '1V.q(None)|1V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
        Observer.Verify();
    end;

    local procedure OpenHV(var P: TestPage "LT MXR HV"; RefuseSet: Text; VetoSet: Text; Mode: Text)
    var
        T: Codeunit "LT MXR Trace";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset(RefuseSet, VetoSet);
        T.SetMode(Mode);
        ClearLastError();
    end;

    local procedure ObserveLastError(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('text', GetLastErrorText());
    end;

    local procedure VerifyUnhandled(var Observer: Codeunit "Probe Observer"; ExpectedCode: Text; ExpectedText: Text; ExpectedTrace: Text)
    var
        T: Codeunit "LT MXR Trace";
    begin
        ObserveLastError(Observer);
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
        Observer.Expect('code', ExpectedCode);
        Observer.Expect('text', ExpectedText);
        Observer.Expect('trace', ExpectedTrace);
        Observer.Verify();
    end;

    local procedure RunHV()
    var
        P: Page "LT MXR HV";
    begin
        P.RunModal();
    end;

    [ConfirmHandler]
    procedure TraceConfirm(Question: Text[1024]; var Reply: Boolean)
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('confirm:' + Question);
        Reply := true;
    end;

    [MessageHandler]
    procedure TraceMessage(Msg: Text[1024])
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('message:' + Msg);
    end;

    [ModalPageHandler]
    procedure ModalOkHC(var P: TestPage "LT MXR HC")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModalOkHF(var P: TestPage "LT MXR HF")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModalOkHG(var P: TestPage "LT MXR HG")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModalOkHK(var P: TestPage "LT MXR HK")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModalOkHA(var P: TestPage "LT MXR HA")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModalOkHB(var P: TestPage "LT MXR HB")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModalOkHV(var P: TestPage "LT MXR HV")
    begin
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure RunOkHC(var P: TestPage "LT MXR HC")
    begin
        ResetTrace();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure RunCloseHC(var P: TestPage "LT MXR HC")
    begin
        ResetTrace();
        P.Close();
    end;

    [PageHandler]
    procedure RunNoneHC(var P: TestPage "LT MXR HC")
    begin
        ResetTrace();
    end;

    [PageHandler]
    procedure RunOkHL(var P: TestPage "LT MXR HL")
    begin
        ResetTrace();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure RunCloseHL(var P: TestPage "LT MXR HL")
    begin
        ResetTrace();
        P.Close();
    end;

    [PageHandler]
    procedure RunNoneHL(var P: TestPage "LT MXR HL")
    begin
        ResetTrace();
    end;

    // A part's OnQueryClosePage trigger refuses the close and that part's subscriber raises after it: the error is shown as a
    // message, the walk ends there, the parent page is not asked and the row the subscriber inserted stays.
    [Test]
    [HandlerFunctions('CollectMessage')]
    procedure RaiseAfterRefusal_Close()
    var
        P: TestPage "LT MXR HV";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1V');
        P.Close();
        VerifyShownRaise(TwoSubscribedParts(), 'SUBERR;', 3);
    end;

    [Test]
    [HandlerFunctions('CollectMessage')]
    procedure RaiseAfterRefusal_OpenView_Close()
    var
        P: TestPage "LT MXR HV";
    begin
        Setup('', '');
        P.OpenView();
        ArmRaise('1V');
        P.Close();
        VerifyShownRaise(TwoSubscribedParts(), 'SUBERR;', 3);
    end;

    [Test]
    [HandlerFunctions('CollectMessage')]
    procedure RaiseAfterRefusal_OpenNew_Close()
    var
        P: TestPage "LT MXR HV";
    begin
        Setup('', '');
        P.OpenNew();
        ArmRaise('1V');
        P.Close();
        VerifyShownRaise(TwoSubscribedParts(), 'SUBERR;', 3);
    end;

    [Test]
    [HandlerFunctions('CollectMessage')]
    procedure RaiseAfterRefusal_Document_Close()
    var
        P: TestPage "LT MXR VD";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1V');
        P.Close();
        VerifyShownRaise(TwoSubscribedParts(), 'SUBERR;', 3);
    end;

    [Test]
    [HandlerFunctions('CollectMessage')]
    procedure RaiseAfterRefusal_List_Close()
    var
        P: TestPage "LT MXR VL";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1V');
        P.Close();
        VerifyShownRaise(TwoSubscribedParts(), 'SUBERR;', 3);
    end;

    [Test]
    [HandlerFunctions('CollectMessage')]
    procedure RaiseAfterRefusal_ListPlus_Close()
    var
        P: TestPage "LT MXR VP";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1V');
        P.Close();
        VerifyShownRaise(TwoSubscribedParts(), 'SUBERR;', 3);
    end;

    [Test]
    [HandlerFunctions('CollectMessage')]
    procedure RaiseAfterRefusal_Worksheet_Close()
    var
        P: TestPage "LT MXR VW";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1V');
        P.Close();
        VerifyShownRaise(TwoSubscribedParts(), 'SUBERR;', 3);
    end;

    [Test]
    [HandlerFunctions('CollectMessage')]
    procedure RaiseAfterRefusal_CardPart_Close()
    var
        P: TestPage "LT MXR HA";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1C');
        P.Close();
        VerifyShownRaise('2V.q(None)|2V.qe(Yes)|1C.q(None)|1C.qe(Yes)', 'SUBERR;', 3);
    end;

    [Test]
    [HandlerFunctions('CollectMessage')]
    procedure RaiseAfterRefusal_FactBox_Close()
    var
        P: TestPage "LT MXR HB";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1V');
        P.Close();
        VerifyShownRaise('1V.q(None)|1V.qe(Yes)', 'SUBERR;', 3);
    end;

    // Without a message handler the shown error cannot be answered, and the insert is rolled back.
    [Test]
    procedure RaiseAfterRefusal_Close_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT MXR Row";
        P: TestPage "LT MXR HV";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1V');
        asserterror P.Close();
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('rows', '2');
        VerifyUnhandled(Observer, 'MissingUIHandler', 'Unhandled UI: Message SUBERR', TwoSubscribedParts());
    end;

    [Test]
    procedure RaiseAfterRefusal_Ok_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT MXR Row";
        P: TestPage "LT MXR HV";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1V');
        asserterror P.OK().Invoke();
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('rows', '2');
        VerifyUnhandled(Observer, 'TestWrapped:MissingUIHandler', 'Unhandled UI: Message SUBERR', TwoSubscribedParts());
    end;

    // A modal page is asked a second time by the platform close, so the walk and the message happen twice.
    [Test]
    [HandlerFunctions('ModalOkHV,CollectMessage')]
    procedure RaiseAfterRefusal_ModalOk()
    var
        P: Page "LT MXR HV";
        Act: Action;
    begin
        Setup('', '');
        ArmRaise('1V');
        Act := P.RunModal();
        Assert.AreEqual('None', Format(Act, 0, 9), 'a refused modal page returns None');
        VerifyShownRaise(TwoSubscribedParts() + '|' + TwoSubscribedParts(), 'SUBERR;SUBERR;', 4);
    end;

    [Test]
    [HandlerFunctions('ModalOkHV,CollectMessage')]
    procedure RaiseAfterRefusal_StaticModalOk()
    var
        Act: Action;
    begin
        Setup('', '');
        ArmRaise('1V');
        Act := Page.RunModal(Page::"LT MXR HV");
        Assert.AreEqual('None', Format(Act, 0, 9), 'a refused modal page returns None');
        VerifyShownRaise(TwoSubscribedParts() + '|' + TwoSubscribedParts(), 'SUBERR;SUBERR;', 4);
    end;

    [Test]
    [HandlerFunctions('ModalOkVL,CollectMessage')]
    procedure RaiseAfterRefusal_LookupModalOk()
    var
        P: Page "LT MXR VL";
        Act: Action;
    begin
        Setup('', '');
        ArmRaise('1V');
        P.LookupMode(true);
        Act := P.RunModal();
        Assert.AreEqual('None', Format(Act, 0, 9), 'a refused modal page returns None');
        VerifyShownRaise(TwoSubscribedParts() + '|' + TwoSubscribedParts(), 'SUBERR;SUBERR;', 4);
    end;

    [Test]
    [HandlerFunctions('ModalOkHA,CollectMessage')]
    procedure RaiseAfterRefusal_CardPart_ModalOk()
    var
        P: Page "LT MXR HA";
        Act: Action;
    begin
        Setup('', '');
        ArmRaise('1C');
        Act := P.RunModal();
        Assert.AreEqual('None', Format(Act, 0, 9), 'a refused modal page returns None');
        VerifyShownRaise('2V.q(None)|2V.qe(Yes)|1C.q(None)|1C.qe(Yes)|2V.q(None)|2V.qe(Yes)|1C.q(None)|1C.qe(Yes)', 'SUBERR;SUBERR;', 4);
    end;

    [Test]
    [HandlerFunctions('ModalOkHB,CollectMessage')]
    procedure RaiseAfterRefusal_FactBox_ModalOk()
    var
        P: Page "LT MXR HB";
        Act: Action;
    begin
        Setup('', '');
        ArmRaise('1V');
        Act := P.RunModal();
        Assert.AreEqual('None', Format(Act, 0, 9), 'a refused modal page returns None');
        VerifyShownRaise('1V.q(None)|1V.qe(Yes)|1V.q(None)|1V.qe(Yes)', 'SUBERR;SUBERR;', 4);
    end;

    [Test]
    [HandlerFunctions('ModalOkHV')]
    procedure RaiseAfterRefusal_ModalOk_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT MXR Row";
    begin
        Setup('', '');
        ArmRaise('1V');
        asserterror RunHV();
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('rows', '2');
        VerifyUnhandled(Observer, 'TestWrapped:MissingUIHandler', 'Unhandled UI: Message SUBERR', TwoSubscribedParts());
    end;

    // The same at the end of a test: the page left open shows the message then.
    [Test]
    [HandlerFunctions('TraceMessage')]
    procedure RaiseAfterRefusalLeft_1_Open()
    var
        P: TestPage "LT MXR HV";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRaise('1V');
    end;

    [Test]
    procedure RaiseAfterRefusalLeft_2_Read()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT MXR Row";
        T: Codeunit "LT MXR Trace";
    begin
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('rows', Format(Row.Count()));
        T.Reset('', '');
        Observer.Expect('trace', TwoSubscribedParts() + '|message:SUBERR');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    // The last declared part (2P) is asked first and allows; the first one (1P) refuses on each page type and open mode.
    [Test]
    procedure RefuseTrigger_OpenView_Close()
    var
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenView();
        ArmRefusal('1P');
        P.Close();
        VerifyRefusedNow('2P.q(None)|1P.q(None)');
    end;

    [Test]
    procedure RefuseTrigger_OpenView_Ok()
    var
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenView();
        ArmRefusal('1P');
        P.OK().Invoke();
        VerifyRefusedNow('2P.q(None)|1P.q(None)');
        Assert.AreEqual('A', P.P1.No.Value(), 'the refused page stays open');
    end;

    [Test]
    procedure RefuseTrigger_OpenNew_Close()
    var
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenNew();
        ArmRefusal('1P');
        P.Close();
        VerifyRefusedNow('2P.q(None)|1P.q(None)');
    end;

    [Test]
    procedure RefuseTrigger_OpenNew_Ok()
    var
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenNew();
        ArmRefusal('1P');
        P.OK().Invoke();
        VerifyRefusedNow('2P.q(None)|1P.q(None)');
        Assert.AreEqual('A', P.P1.No.Value(), 'the refused page stays open');
    end;

    [Test]
    procedure RefuseTrigger_Document_Close()
    var
        P: TestPage "LT MXR HD";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRefusal('1P');
        P.Close();
        VerifyRefusedNow('2P.q(None)|1P.q(None)');
    end;

    [Test]
    procedure RefuseTrigger_List_Close()
    var
        P: TestPage "LT MXR HL";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRefusal('1P');
        P.Close();
        VerifyRefusedNow('2P.q(None)|1P.q(None)');
    end;

    [Test]
    procedure RefuseTrigger_ListPlus_Close()
    var
        P: TestPage "LT MXR HP";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRefusal('1P');
        P.Close();
        VerifyRefusedNow('2P.q(None)|1P.q(None)');
    end;

    [Test]
    procedure RefuseTrigger_Worksheet_Close()
    var
        P: TestPage "LT MXR HW";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRefusal('1P');
        P.Close();
        VerifyRefusedNow('2P.q(None)|1P.q(None)');
    end;

    // A page left open with a refusing part: the walk at the end of the test stops at the refusal and raises nothing.
    [Test]
    procedure RefuseLeft_1_Open()
    var
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenEdit();
        ArmRefusal('1P');
    end;

    [Test]
    procedure RefuseLeft_2_Read()
    begin
        VerifyLeftTrace('2P.q(None)|1P.q(None)');
    end;

    [Test]
    procedure RefuseLeftView_1_Open()
    var
        P: TestPage "LT MXR HC";
    begin
        Setup('', '');
        P.OpenView();
        ArmRefusal('1P');
    end;

    [Test]
    procedure RefuseLeftView_2_Read()
    begin
        VerifyLeftTrace('2P.q(None)|1P.q(None)');
    end;

    [Test]
    procedure VetoLeft_1_Open()
    var
        T: Codeunit "LT MXR Trace";
        P: TestPage "LT MXR HV";
    begin
        Setup('', '');
        P.OpenEdit();
        T.Reset('', '1V');
    end;

    [Test]
    procedure VetoLeft_2_Read()
    begin
        VerifyLeftTrace(TwoSubscribedParts());
    end;

    local procedure ArmRefusal(RefuseSet: Text)
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Reset(RefuseSet, '');
        ClearLastError();
    end;

    local procedure ArmRaise(RefuseSet: Text)
    var
        T: Codeunit "LT MXR Trace";
    begin
        Messages := '';
        T.Reset(RefuseSet, '');
        T.SetMode('error-write');
        ClearLastError();
    end;

    local procedure TwoSubscribedParts(): Text
    begin
        exit('2V.q(None)|2V.qe(Yes)|1V.q(None)|1V.qe(Yes)');
    end;

    local procedure VerifyShownRaise(ExpectedTrace: Text; ExpectedMessages: Text; ExpectedRows: Integer)
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT MXR Row";
        T: Codeunit "LT MXR Trace";
    begin
        ObserveLastError(Observer);
        Observer.Observe('trace', T.GetTrace());
        Observer.Observe('messages', Messages);
        Observer.Observe('rows', Format(Row.Count()));
        T.Reset('', '');
        Observer.Expect('code', 'Dialog');
        Observer.Expect('text', 'SUBERR');
        Observer.Expect('trace', ExpectedTrace);
        Observer.Expect('messages', ExpectedMessages);
        Observer.Expect('rows', Format(ExpectedRows));
        Observer.Verify();
    end;

    local procedure VerifyRefusedNow(ExpectedTrace: Text)
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
    begin
        ObserveLastError(Observer);
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
        VerifyRefused(Observer, ExpectedTrace);
    end;

    local procedure VerifyLeftTrace(ExpectedTrace: Text)
    var
        Observer: Codeunit "Probe Observer";
        T: Codeunit "LT MXR Trace";
    begin
        Observer.Observe('trace', T.GetTrace());
        T.Reset('', '');
        Observer.Expect('trace', ExpectedTrace);
        Observer.Verify();
    end;

    [MessageHandler]
    procedure CollectMessage(Msg: Text[1024])
    begin
        Messages += Msg + ';';
    end;

    [ModalPageHandler]
    procedure ModalOkVL(var P: TestPage "LT MXR VL")
    begin
        P.OK().Invoke();
    end;

    var
        Assert: Codeunit Assert;
        Messages: Text;
}
