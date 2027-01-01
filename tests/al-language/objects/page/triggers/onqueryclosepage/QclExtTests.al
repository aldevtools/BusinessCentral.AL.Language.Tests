// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert; QclExtFixtures.al
// Probe: al-runner issue 12341. Every expected value was measured on BC 28.5 (standalone app); the pull request run covers 27.5 and 29.0.
// Area: OnQueryClosePage of a report extension's request page (bare exit, Clear, a call that takes the return value by reference),
//   two extensions, a base trigger that answers Yes with an extension that answers No, an extension field, Report.RunModal with and
//   without the window flag, and the report's own trigger answering No with and without an extension that has no requestpage section.
//   A handler presses OK, Cancel or leaves the page open. The report's own trigger answering No also under a report variable, a Run
//   with a record, RunRequestPage with and without a dataset, and with a handler that fails with an error.
// Each expected value is the log of the test (the handler, the triggers, the report's triggers, "ran" after the call) followed by
// the last error.

codeunit 99853 "QCL Ext Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL Ext State";
        Path: Text;

    local procedure Start(NewPath: Text)
    begin
        Path := NewPath;
        State.Start();
        ClearLastError();
        Commit();
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, State.Log() + 'err=' + GetLastErrorCode() + '/' + GetLastErrorText(), 'log and last error');
    end;

    local procedure Clean(Expected: Text)
    begin
        Check(Expected + 'err=/');
    end;

    local procedure Vetoed(Expected: Text)
    begin
        Check(Expected + 'err=FormCloseNotAllowed/The page cannot be closed at this time.');
    end;

    local procedure Run(ReportId: Integer; NewPath: Text)
    begin
        Start(NewPath);
        Report.Run(ReportId);
        State.Add('ran');
    end;

    local procedure Modal(ReportId: Integer; NewPath: Text)
    begin
        Start(NewPath);
        Report.RunModal(ReportId);
        State.Add('ran');
    end;

    local procedure Window(ReportId: Integer; NewPath: Text)
    begin
        Start(NewPath);
        Report.RunModal(ReportId, true);
        State.Add('ran');
    end;

    [RequestPageHandler]
    procedure HPlain(var RP: TestRequestPage "QCL X Plain")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if Path = 'ok' then
            RP.OK().Invoke();
        if Path = 'cancel' then
            RP.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HClear(var RP: TestRequestPage "QCL X Clear")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if Path = 'ok' then
            RP.OK().Invoke();
        if Path = 'cancel' then
            RP.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HWrites(var RP: TestRequestPage "QCL X Writes")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if Path = 'ok' then
            RP.OK().Invoke();
        if Path = 'cancel' then
            RP.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HReads(var RP: TestRequestPage "QCL X Reads")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if Path = 'ok' then
            RP.OK().Invoke();
        if Path = 'cancel' then
            RP.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HVeto(var RP: TestRequestPage "QCL X Veto")
    begin
        State.Add('h');
        if Path = 'caught' then begin
            asserterror RP.ChoiceCtl.SetValue('bad');
            Assert.ExpectedError('bad choice');
            State.Add('caught');
        end;
        RP.ChoiceCtl.SetValue('a');
        case Path of
            'ok', 'caught':
                RP.OK().Invoke();
            'cancel':
                RP.Cancel().Invoke();
            'after':
                begin
                    RP.OK().Invoke();
                    RP.ChoiceCtl.SetValue('b');
                    State.Add('read=' + RP.ChoiceCtl.Value());
                end;
        end;
    end;

    [RequestPageHandler]
    procedure HVetoExt(var RP: TestRequestPage "QCL X Veto Extended")
    begin
        State.Add('h');
        if Path = 'caught' then begin
            asserterror RP.ChoiceCtl.SetValue('bad');
            Assert.ExpectedError('bad choice');
            State.Add('caught');
        end;
        RP.ChoiceCtl.SetValue('a');
        case Path of
            'ok', 'caught':
                RP.OK().Invoke();
            'cancel':
                RP.Cancel().Invoke();
            'after':
                begin
                    RP.OK().Invoke();
                    RP.ChoiceCtl.SetValue('b');
                    State.Add('read=' + RP.ChoiceCtl.Value());
                end;
        end;
    end;

    [RequestPageHandler]
    procedure HTwo(var RP: TestRequestPage "QCL X Two")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if Path = 'ok' then
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HBase(var RP: TestRequestPage "QCL X Base")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if Path = 'ok' then
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HField(var RP: TestRequestPage "QCL X Field")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        RP.ExtCtl.SetValue('x');
        if Path = 'ok' then
            RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HOne(var RP: TestRequestPage "QCL X One")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if Path = 'ok' then
            RP.OK().Invoke();
        if Path = 'cancel' then
            RP.Cancel().Invoke();
        if Path = 'err' then begin
            State.Add('hEnd');
            Error('from the handler');
        end;
    end;

    [RequestPageHandler]
    procedure HYes(var RP: TestRequestPage "QCL X Yes")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
    end;

    [RequestPageHandler]
    procedure HRows(var RP: TestRequestPage "QCL X Rows")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        State.Add('hEnd');
        if Path = 'err' then
            Error('from the handler');
    end;

    [RequestPageHandler]
    procedure HNoItems(var RP: TestRequestPage "QCL X No Items")
    begin
    end;

    // The extension's trigger only has a bare exit.

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Plain_OK()
    begin
        Run(Report::"QCL X Plain", 'ok');
        Clean('h;Q OK;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Plain_Cancel()
    begin
        Run(Report::"QCL X Plain", 'cancel');
        Clean('h;Q Cancel;ran;');
    end;

    [Test]
    [HandlerFunctions('HPlain')]
    procedure Plain_Leave()
    begin
        Run(Report::"QCL X Plain", 'leave');
        Clean('h;Q Cancel;ran;');
    end;

    // Clear on the named return value of the extension's trigger.

    [Test]
    [HandlerFunctions('HClear')]
    procedure Clear_OK()
    begin
        Run(Report::"QCL X Clear", 'ok');
        Vetoed('h;Q OK;now=No;Q Cancel;now=No;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HClear')]
    procedure Clear_Cancel()
    begin
        Run(Report::"QCL X Clear", 'cancel');
        Vetoed('h;Q Cancel;now=No;Q Cancel;now=No;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HClear')]
    procedure Clear_Leave()
    begin
        Run(Report::"QCL X Clear", 'leave');
        Vetoed('h;Q Cancel;now=No;Pre=a;ran;');
    end;

    // The return value passed by reference and set to false.

    [Test]
    [HandlerFunctions('HWrites')]
    procedure Writes_OK()
    begin
        Run(Report::"QCL X Writes", 'ok');
        Vetoed('h;Q OK;got=Yes;Q Cancel;got=Yes;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HWrites')]
    procedure Writes_Cancel()
    begin
        Run(Report::"QCL X Writes", 'cancel');
        Vetoed('h;Q Cancel;got=Yes;Q Cancel;got=Yes;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HWrites')]
    procedure Writes_Leave()
    begin
        Run(Report::"QCL X Writes", 'leave');
        Vetoed('h;Q Cancel;got=Yes;Pre=a;ran;');
    end;

    // The return value passed by reference and only read.

    [Test]
    [HandlerFunctions('HReads')]
    procedure Reads_OK()
    begin
        Run(Report::"QCL X Reads", 'ok');
        Clean('h;Q OK;got=Yes;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HReads')]
    procedure Reads_Cancel()
    begin
        Run(Report::"QCL X Reads", 'cancel');
        Clean('h;Q Cancel;got=Yes;ran;');
    end;

    [Test]
    [HandlerFunctions('HReads')]
    procedure Reads_Leave()
    begin
        Run(Report::"QCL X Reads", 'leave');
        Clean('h;Q Cancel;got=Yes;ran;');
    end;

    // The report's own trigger answers No, no extension. Run, RunModal, RunModal with the window flag.

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Run_OK()
    begin
        Run(Report::"QCL X Veto", 'ok');
        Vetoed('h;Q OK a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Run_Cancel()
    begin
        Run(Report::"QCL X Veto", 'cancel');
        Vetoed('h;Q Cancel a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Run_Leave()
    begin
        Run(Report::"QCL X Veto", 'leave');
        Vetoed('h;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Run_Caught()
    begin
        Run(Report::"QCL X Veto", 'caught');
        Vetoed('h;caught;Q OK a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Run_After()
    begin
        Run(Report::"QCL X Veto", 'after');
        Vetoed('h;Q OK a;read=b;Q Cancel b;Pre=b;Post=b;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Modal_OK()
    begin
        Modal(Report::"QCL X Veto", 'ok');
        Vetoed('h;Q OK a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Modal_Cancel()
    begin
        Modal(Report::"QCL X Veto", 'cancel');
        Vetoed('h;Q Cancel a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Modal_Leave()
    begin
        Modal(Report::"QCL X Veto", 'leave');
        Vetoed('h;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Modal_Caught()
    begin
        Modal(Report::"QCL X Veto", 'caught');
        Vetoed('h;caught;Q OK a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Modal_After()
    begin
        Modal(Report::"QCL X Veto", 'after');
        Vetoed('h;Q OK a;read=b;Q Cancel b;Pre=b;Post=b;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Window_OK()
    begin
        Window(Report::"QCL X Veto", 'ok');
        Vetoed('h;Q OK a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Window_Cancel()
    begin
        Window(Report::"QCL X Veto", 'cancel');
        Vetoed('h;Q Cancel a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Window_Leave()
    begin
        Window(Report::"QCL X Veto", 'leave');
        Vetoed('h;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Window_Caught()
    begin
        Window(Report::"QCL X Veto", 'caught');
        Vetoed('h;caught;Q OK a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVeto')]
    procedure Window_After()
    begin
        Window(Report::"QCL X Veto", 'after');
        Vetoed('h;Q OK a;read=b;Q Cancel b;Pre=b;Post=b;ran;');
    end;

    // The same report with an extension that has no requestpage section.

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XRun_OK()
    begin
        Run(Report::"QCL X Veto Extended", 'ok');
        Vetoed('h;Q OK a;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XRun_Leave()
    begin
        Run(Report::"QCL X Veto Extended", 'leave');
        Vetoed('h;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XModal_OK()
    begin
        Modal(Report::"QCL X Veto Extended", 'ok');
        Vetoed('h;Q OK a;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XModal_Cancel()
    begin
        Modal(Report::"QCL X Veto Extended", 'cancel');
        Vetoed('h;Q Cancel a;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XModal_Leave()
    begin
        Modal(Report::"QCL X Veto Extended", 'leave');
        Vetoed('h;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XModal_Caught()
    begin
        Modal(Report::"QCL X Veto Extended", 'caught');
        Vetoed('h;caught;Q OK a;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XModal_After()
    begin
        Modal(Report::"QCL X Veto Extended", 'after');
        Vetoed('h;Q OK a;read=b;Q Cancel b;Pre=b;XPre;Post=b;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XWindow_OK()
    begin
        Window(Report::"QCL X Veto Extended", 'ok');
        Vetoed('h;Q OK a;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XWindow_Cancel()
    begin
        Window(Report::"QCL X Veto Extended", 'cancel');
        Vetoed('h;Q Cancel a;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XWindow_Leave()
    begin
        Window(Report::"QCL X Veto Extended", 'leave');
        Vetoed('h;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XWindow_Caught()
    begin
        Window(Report::"QCL X Veto Extended", 'caught');
        Vetoed('h;caught;Q OK a;Q Cancel a;Pre=a;XPre;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HVetoExt')]
    procedure XWindow_After()
    begin
        Window(Report::"QCL X Veto Extended", 'after');
        Vetoed('h;Q OK a;read=b;Q Cancel b;Pre=b;XPre;Post=b;ran;');
    end;

    // Two extensions; a base trigger that answers Yes; an extension field.

    [Test]
    [HandlerFunctions('HTwo')]
    procedure Two_OK()
    begin
        Run(Report::"QCL X Two", 'ok');
        Vetoed('h;A OK;B OK;A Cancel;B Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HTwo')]
    procedure Two_Leave()
    begin
        Run(Report::"QCL X Two", 'leave');
        Vetoed('h;A Cancel;B Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HBase')]
    procedure Base_OK()
    begin
        Run(Report::"QCL X Base", 'ok');
        Vetoed('h;Q OK;A OK;Q Cancel;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HBase')]
    procedure Base_Leave()
    begin
        Run(Report::"QCL X Base", 'leave');
        Vetoed('h;Q Cancel;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HField')]
    procedure Field_OK()
    begin
        Run(Report::"QCL X Field", 'ok');
        Vetoed('h;A OK x;A Cancel x;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HField')]
    procedure Field_Leave()
    begin
        Run(Report::"QCL X Field", 'leave');
        Vetoed('h;A Cancel x;Pre=a;ran;');
    end;

    // One extension, Report.RunModal.

    [Test]
    [HandlerFunctions('HOne')]
    procedure OneModal_OK()
    begin
        Modal(Report::"QCL X One", 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOne')]
    procedure OneModal_Cancel()
    begin
        Modal(Report::"QCL X One", 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOne')]
    procedure OneModal_Leave()
    begin
        Modal(Report::"QCL X One", 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOne')]
    procedure OneWindow_OK()
    begin
        Window(Report::"QCL X One", 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOne')]
    procedure OneWindow_Cancel()
    begin
        Window(Report::"QCL X One", 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOne')]
    procedure OneWindow_Leave()
    begin
        Window(Report::"QCL X One", 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HYes')]
    procedure YesModal_Leave()
    begin
        Modal(Report::"QCL X Yes", 'leave');
        Clean('h;A Cancel;ran;');
    end;

    [Test]
    [HandlerFunctions('HYes')]
    procedure YesWindow_Leave()
    begin
        Window(Report::"QCL X Yes", 'leave');
        Clean('h;A Cancel;ran;');
    end;

    // The report's own trigger answers No under a report variable, a Run with a record, and RunRequestPage.

    [Test]
    [HandlerFunctions('HVeto')]
    procedure VariableRun_OK()
    var
        Rep: Report "QCL X Veto";
    begin
        Start('ok');
        Rep.Run();
        State.Add('ran');
        Vetoed('h;Q OK a;Q Cancel a;Pre=a;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure RecordRun_Leave()
    var
        IntRec: Record Integer;
    begin
        Start('leave');
        Report.Run(Report::"QCL X Rows", true, false, IntRec);
        State.Add('ran');
        Vetoed('Init;h;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Params_Leave()
    var
        Params: Text;
    begin
        Start('leave');
        Params := Report.RunRequestPage(Report::"QCL X Rows");
        State.Add('ran');
        Vetoed('Init;h;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
        Assert.AreEqual('<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL X Rows" id="99866"><DataItems><DataItem name="Num">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', Params, 'returned parameters');
    end;

    [Test]
    [HandlerFunctions('HNoItems')]
    procedure ParamsNoItems_Leave()
    var
        Params: Text;
    begin
        Start('leave');
        Params := Report.RunRequestPage(Report::"QCL X No Items");
        Assert.AreEqual('<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL X No Items" id="99867" />', Params, 'returned parameters');
    end;

    // The handler fails with an error after it wrote a value.

    [Test]
    [HandlerFunctions('HRows')]
    procedure Error_Variable()
    var
        Rep: Report "QCL X Rows";
    begin
        Start('err');
        asserterror Rep.Run();
        State.Add('ran');
        Check('Init;h;hEnd;Q Cancel a;ran;err=Dialog/from the handler');
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Error_Params()
    var
        Params: Text;
    begin
        Start('err');
        asserterror Params := Report.RunRequestPage(Report::"QCL X Rows");
        State.Add('ran');
        Check('Init;h;hEnd;Q Cancel a;ran;err=Dialog/from the handler');
        Assert.AreEqual('', Params, 'returned parameters');
    end;

    [Test]
    [HandlerFunctions('HOne')]
    procedure ErrorExt_Run()
    begin
        Start('err');
        asserterror Report.Run(Report::"QCL X One");
        State.Add('ran');
        Check('h;hEnd;A Cancel;ran;err=Dialog/from the handler');
    end;
}
