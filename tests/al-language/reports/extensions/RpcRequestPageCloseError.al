// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects in RpcRequestPageCloseObjects.al
// local object: the reports, extensions and log are under test.
// Probe (al-runner issue 10580): an Error in OnClosePage or OnQueryClosePage of a report request page, raised by the report's own
//   trigger or by the extension's, at OK, Cancel, with the page left open, and after a handler that raises itself. Forms: Report.Run,
//   Report.RunModal, a report variable's RunModal and Report.RunRequestPage. Without an extension and with one.
// What BC showed:
//   OnClosePage error: the call fails with TestWrapped "One or more errors occurred while closing the page.\\<text>"; the report does not run.
//   OnQueryClosePage error: the text shows as a message (twice after OK or Cancel, once with the page left open), the call succeeds, the
//     report runs (also for RunRequestPage, which returns parameters) and the last error holds the text. Later close triggers do not run.
//   A handler that raises: the handler's error wins; the close triggers still run, and no close error is reported.
//   Order: report OnQueryClosePage, extension OnQueryClosePage, report OnClosePage, extension OnClosePage.
// Not here: an OnQueryClosePage that answers false (ErqRequestPageMatrix.al), and a subscriber to OnQueryClosePageEvent of these
//   reports (AL0280, the compiler refuses it).
// BC versions: measured on 27.5 and 28.5, every cell here the same. Standalone run, not yet run in this form.

codeunit 62056 "RPC Close Error Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RPC Log";
        Observer: Codeunit "Probe Observer";

    local procedure Start(Raiser: Text; Ending: Text)
    begin
        Log.Reset(Raiser, Ending);
        ClearLastError();
    end;

    local procedure Check(Ok: Text; ErrorText: Text; ErrorCode: Text; Entries: Text)
    begin
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Expect('ok', Ok);
        Observer.Expect('run|text', ErrorText);
        Observer.Expect('run|code', ErrorCode);
        Observer.Expect('log', Entries);
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRun(ReportId: Integer)
    begin
        Report.Run(ReportId);
    end;

    [TryFunction]
    local procedure TryRunModal(ReportId: Integer)
    begin
        Report.RunModal(ReportId);
    end;

    [TryFunction]
    local procedure TryRunRequestPage(ReportId: Integer)
    begin
        Log.Add('len=' + Format(StrLen(Report.RunRequestPage(ReportId)) > 0));
    end;

    [TryFunction]
    local procedure TryVarRunModalP0()
    var
        Rep: Report "RPC P0";
    begin
        Rep.RunModal();
    end;

    [TryFunction]
    local procedure TryVarRunModalP2()
    var
        Rep: Report "RPC P2";
    begin
        Rep.RunModal();
    end;

    [TryFunction]
    local procedure TryVarRunModalP3()
    var
        Rep: Report "RPC P3";
    begin
        Rep.RunModal();
    end;

    [TryFunction]
    local procedure TryVarRunModalP4()
    var
        Rep: Report "RPC P4";
    begin
        Rep.RunModal();
    end;

    // No extension.

    [Test]
    [HandlerFunctions('HP0')]
    procedure NoExt_OnClosePageError_Run_Ok()
    begin
        Start('BC', 'OK');
        Observer.Observe('ok', Format(TryRun(Report::"RPC P0")));
        Check('No', 'One or more errors occurred while closing the page.\\bc boom', 'TestWrapped', 'h;bq;bc;');
    end;

    [Test]
    [HandlerFunctions('HP0')]
    procedure NoExt_OnClosePageError_RunModal_Cancel()
    begin
        Start('BC', 'CANCEL');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P0")));
        Check('No', 'One or more errors occurred while closing the page.\\bc boom', 'TestWrapped', 'h;bq;bc;');
    end;

    [Test]
    [HandlerFunctions('HP0')]
    procedure NoExt_OnClosePageError_RunModal_LeftOpen()
    begin
        Start('BC', 'LEAVE');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P0")));
        Check('No', 'One or more errors occurred while closing the page.\\bc boom', 'TestWrapped', 'h;hend;bq;bc;');
    end;

    [Test]
    [HandlerFunctions('HP0')]
    procedure NoExt_OnClosePageError_VarRunModal_LeftOpen()
    begin
        Start('BC', 'LEAVE');
        Observer.Observe('ok', Format(TryVarRunModalP0()));
        Check('No', 'One or more errors occurred while closing the page.\\bc boom', 'TestWrapped', 'h;hend;bq;bc;');
    end;

    [Test]
    [HandlerFunctions('HP0')]
    procedure NoExt_OnClosePageError_RunRequestPage_Ok()
    begin
        Start('BC', 'OK');
        Observer.Observe('ok', Format(TryRunRequestPage(Report::"RPC P0")));
        Check('No', 'One or more errors occurred while closing the page.\\bc boom', 'TestWrapped', 'h;bq;bc;');
    end;

    [Test]
    [HandlerFunctions('HP0')]
    procedure NoExt_OnClosePageError_HandlerRaises()
    begin
        Start('BC', 'RAISE');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P0")));
        Check('No', 'handler boom', 'Dialog', 'h;bq;bc;');
    end;

    [Test]
    [HandlerFunctions('HP0,Msg')]
    procedure NoExt_QueryCloseError_RunModal_Ok()
    begin
        Start('BQ', 'OK');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P0")));
        Check('Yes', 'bq boom', 'Dialog', 'h;bq;msg:bq boom;hend;bq;msg:bq boom;pre;row;');
    end;

    [Test]
    [HandlerFunctions('HP0,Msg')]
    procedure NoExt_QueryCloseError_Run_Cancel()
    begin
        Start('BQ', 'CANCEL');
        Observer.Observe('ok', Format(TryRun(Report::"RPC P0")));
        Check('Yes', 'bq boom', 'Dialog', 'h;bq;msg:bq boom;hend;bq;msg:bq boom;pre;row;');
    end;

    [Test]
    [HandlerFunctions('HP0,Msg')]
    procedure NoExt_QueryCloseError_VarRunModal_LeftOpen()
    begin
        Start('BQ', 'LEAVE');
        Observer.Observe('ok', Format(TryVarRunModalP0()));
        Check('Yes', 'bq boom', 'Dialog', 'h;hend;bq;msg:bq boom;pre;row;');
    end;

    [Test]
    [HandlerFunctions('HP0,Msg')]
    procedure NoExt_QueryCloseError_RunRequestPage_Ok()
    begin
        Start('BQ', 'OK');
        Observer.Observe('ok', Format(TryRunRequestPage(Report::"RPC P0")));
        Check('Yes', 'bq boom', 'Dialog', 'h;bq;msg:bq boom;hend;bq;msg:bq boom;pre;row;len=Yes;');
    end;

    [Test]
    [HandlerFunctions('HP0,Msg')]
    procedure NoExt_QueryCloseError_HandlerRaises()
    begin
        Start('BQ', 'RAISE');
        Observer.Observe('ok', Format(TryRun(Report::"RPC P0")));
        Check('No', 'handler boom', 'Dialog', 'h;bq;msg:bq boom;');
    end;

    // An extension without close triggers: the report's own triggers.

    [Test]
    [HandlerFunctions('HP1')]
    procedure ExtNoCloseTrigger_OnClosePageError_RunModal_LeftOpen()
    begin
        Start('BC', 'LEAVE');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P1")));
        Check('No', 'One or more errors occurred while closing the page.\\bc boom', 'TestWrapped', 'eopen;h;hend;bq;bc;');
    end;

    [Test]
    [HandlerFunctions('HP1,Msg')]
    procedure ExtNoCloseTrigger_QueryCloseError_Run_Ok()
    begin
        Start('BQ', 'OK');
        Observer.Observe('ok', Format(TryRun(Report::"RPC P1")));
        Check('Yes', 'bq boom', 'Dialog', 'eopen;h;bq;msg:bq boom;hend;bq;msg:bq boom;pre;row;erow;');
    end;

    // An extension with OnClosePage.

    [Test]
    [HandlerFunctions('HP2')]
    procedure ExtClose_ExtOnClosePageError_Run_Ok()
    begin
        Start('EC', 'OK');
        Observer.Observe('ok', Format(TryRun(Report::"RPC P2")));
        Check('No', 'One or more errors occurred while closing the page.\\ec boom', 'TestWrapped', 'eopen;h;bq;bc;ec;');
    end;

    [Test]
    [HandlerFunctions('HP2')]
    procedure ExtClose_ExtOnClosePageError_VarRunModal_Cancel()
    begin
        Start('EC', 'CANCEL');
        Observer.Observe('ok', Format(TryVarRunModalP2()));
        Check('No', 'One or more errors occurred while closing the page.\\ec boom', 'TestWrapped', 'eopen;h;bq;bc;ec;');
    end;

    [Test]
    [HandlerFunctions('HP2')]
    procedure ExtClose_ExtOnClosePageError_RunRequestPage_LeftOpen()
    begin
        Start('EC', 'LEAVE');
        Observer.Observe('ok', Format(TryRunRequestPage(Report::"RPC P2")));
        Check('No', 'One or more errors occurred while closing the page.\\ec boom', 'TestWrapped', 'eopen;h;hend;bq;bc;ec;');
    end;

    [Test]
    [HandlerFunctions('HP2')]
    procedure ExtClose_ExtOnClosePageError_HandlerRaises()
    begin
        Start('EC', 'RAISE');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P2")));
        Check('No', 'handler boom', 'Dialog', 'eopen;h;bq;bc;ec;');
    end;

    [Test]
    [HandlerFunctions('HP2')]
    procedure ExtClose_ReportOnClosePageError_StopsExtOnClosePage()
    begin
        Start('BC', 'OK');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P2")));
        Check('No', 'One or more errors occurred while closing the page.\\bc boom', 'TestWrapped', 'eopen;h;bq;bc;');
    end;

    [Test]
    [HandlerFunctions('HP2,Msg')]
    procedure ExtClose_ReportQueryCloseError_HandlerRaises()
    begin
        Start('BQ', 'RAISE');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P2")));
        Check('No', 'handler boom', 'Dialog', 'eopen;h;bq;msg:bq boom;');
    end;

    // An extension with OnQueryClosePage.

    [Test]
    [HandlerFunctions('HP3,Msg')]
    procedure ExtQuery_ExtQueryCloseError_Run_Ok()
    begin
        Start('EQ', 'OK');
        Observer.Observe('ok', Format(TryRun(Report::"RPC P3")));
        Check('Yes', 'eq boom', 'Dialog', 'eopen;h;bq;eq;msg:eq boom;hend;bq;eq;msg:eq boom;pre;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HP3,Msg')]
    procedure ExtQuery_ExtQueryCloseError_RunModal_Cancel()
    begin
        Start('EQ', 'CANCEL');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P3")));
        Check('Yes', 'eq boom', 'Dialog', 'eopen;h;bq;eq;msg:eq boom;hend;bq;eq;msg:eq boom;pre;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HP3,Msg')]
    procedure ExtQuery_ExtQueryCloseError_VarRunModal_LeftOpen()
    begin
        Start('EQ', 'LEAVE');
        Observer.Observe('ok', Format(TryVarRunModalP3()));
        Check('Yes', 'eq boom', 'Dialog', 'eopen;h;hend;bq;eq;msg:eq boom;pre;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HP3,Msg')]
    procedure ExtQuery_ExtQueryCloseError_RunRequestPage_Ok()
    begin
        Start('EQ', 'OK');
        Observer.Observe('ok', Format(TryRunRequestPage(Report::"RPC P3")));
        Check('Yes', 'eq boom', 'Dialog', 'eopen;h;bq;eq;msg:eq boom;hend;bq;eq;msg:eq boom;pre;row;erow;len=Yes;');
    end;

    [Test]
    [HandlerFunctions('HP3,Msg')]
    procedure ExtQuery_ExtQueryCloseError_HandlerRaises()
    begin
        Start('EQ', 'RAISE');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P3")));
        Check('No', 'handler boom', 'Dialog', 'eopen;h;bq;eq;msg:eq boom;');
    end;

    [Test]
    [HandlerFunctions('HP3,Msg')]
    procedure ExtQuery_ReportQueryCloseError_StopsExtQueryClose()
    begin
        Start('BQ', 'OK');
        Observer.Observe('ok', Format(TryRun(Report::"RPC P3")));
        Check('Yes', 'bq boom', 'Dialog', 'eopen;h;bq;msg:bq boom;hend;bq;msg:bq boom;pre;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HP3,Msg')]
    procedure ExtQuery_ReportQueryCloseError_HandlerRaises()
    begin
        Start('BQ', 'RAISE');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P3")));
        Check('No', 'handler boom', 'Dialog', 'eopen;h;bq;msg:bq boom;');
    end;

    [Test]
    [HandlerFunctions('HP3')]
    procedure ExtQuery_ReportOnClosePageError_RunModal_Ok()
    begin
        Start('BC', 'OK');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P3")));
        Check('No', 'One or more errors occurred while closing the page.\\bc boom', 'TestWrapped', 'eopen;h;bq;eq;bc;');
    end;

    // An extension with both close triggers.

    [Test]
    [HandlerFunctions('HP4')]
    procedure ExtBoth_ExtOnClosePageError_RunModal_Ok()
    begin
        Start('EC', 'OK');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P4")));
        Check('No', 'One or more errors occurred while closing the page.\\ec boom', 'TestWrapped', 'eopen;h;bq;eq;bc;ec;');
    end;

    [Test]
    [HandlerFunctions('HP4,Msg')]
    procedure ExtBoth_ExtQueryCloseError_RunModal_LeftOpen()
    begin
        Start('EQ', 'LEAVE');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P4")));
        Check('Yes', 'eq boom', 'Dialog', 'eopen;h;hend;bq;eq;msg:eq boom;pre;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HP4,Msg')]
    procedure ExtBoth_ReportQueryCloseError_VarRunModal_LeftOpen()
    begin
        Start('BQ', 'LEAVE');
        Observer.Observe('ok', Format(TryVarRunModalP4()));
        Check('Yes', 'bq boom', 'Dialog', 'eopen;h;hend;bq;msg:bq boom;pre;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HP4')]
    procedure ExtBoth_ReportOnClosePageError_HandlerRaises()
    begin
        Start('BC', 'RAISE');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC P4")));
        Check('No', 'handler boom', 'Dialog', 'eopen;h;bq;eq;bc;');
    end;

    [RequestPageHandler]
    procedure HP0(var RP: TestRequestPage "RPC P0")
    begin
        Log.Add('h');
        case Log.Mode() of
            'OK':
                RP.OK().Invoke();
            'CANCEL':
                RP.Cancel().Invoke();
            'RAISE':
                Error('handler boom');
        end;
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HP1(var RP: TestRequestPage "RPC P1")
    begin
        Log.Add('h');
        case Log.Mode() of
            'OK':
                RP.OK().Invoke();
            'CANCEL':
                RP.Cancel().Invoke();
            'RAISE':
                Error('handler boom');
        end;
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HP2(var RP: TestRequestPage "RPC P2")
    begin
        Log.Add('h');
        case Log.Mode() of
            'OK':
                RP.OK().Invoke();
            'CANCEL':
                RP.Cancel().Invoke();
            'RAISE':
                Error('handler boom');
        end;
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HP3(var RP: TestRequestPage "RPC P3")
    begin
        Log.Add('h');
        case Log.Mode() of
            'OK':
                RP.OK().Invoke();
            'CANCEL':
                RP.Cancel().Invoke();
            'RAISE':
                Error('handler boom');
        end;
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HP4(var RP: TestRequestPage "RPC P4")
    begin
        Log.Add('h');
        case Log.Mode() of
            'OK':
                RP.OK().Invoke();
            'CANCEL':
                RP.Cancel().Invoke();
            'RAISE':
                Error('handler boom');
        end;
        Log.Add('hend');
    end;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Log.Add('msg:' + Message);
    end;
}
