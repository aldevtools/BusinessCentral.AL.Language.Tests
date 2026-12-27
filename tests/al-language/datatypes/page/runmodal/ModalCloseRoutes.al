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
// BC versions: 27, 28, 29
codeunit 88303 "LT MXR Close Routes"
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
}
