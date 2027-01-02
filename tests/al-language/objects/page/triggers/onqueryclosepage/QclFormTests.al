// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert; QclFormFixtures.al
// Probe: al-runner issue 12341. Every expected value was measured on BC 28.5 (standalone app); the pull request run covers 27.5 and 29.0.
// Area: a request page whose OnQueryClosePage answers No, under every way to start the report: Run and RunModal on a report
//   variable, Report.Run with the window flag and the printer flag, Report.Run with a record, Report.RunModal with the window flag,
//   and RunRequestPage (static, on a variable, with an empty parameter text). The report's own trigger and a report extension's.
//   The platform closes with Cancel after a vetoed close and the report runs, also inside RunRequestPage, which then returns
//   parameters without an Options element.
//   Not measured: a veto with a non-empty parameter text or a filtered data item in RunRequestPage.
// Each expected value is the log of the test followed by the last error; for RunRequestPage also the returned text.

codeunit 99855 "QCL Form Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL Form State";
        Path: Text;
        Params: Text;

    local procedure Start(NewPath: Text; Answer: Boolean)
    begin
        Path := NewPath;
        Params := '';
        State.Start(Answer);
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

    local procedure CheckParams(Expected: Text)
    begin
        Assert.AreEqual(Expected, Params, 'returned parameters');
    end;

    local procedure NoOptions(): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL F Rows" id="99865"><DataItems><DataItem name="Num">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    local procedure Own(Form: Text; NewPath: Text)
    var
        Rep: Report "QCL F Own";
    begin
        Start(NewPath, false);
        case Form of
            'var':
                Rep.Run();
            'varm':
                Rep.RunModal();
            'idw':
                Report.Run(Report::"QCL F Own", true);
            'idwp':
                Report.Run(Report::"QCL F Own", true, true);
            'modwp':
                Report.RunModal(Report::"QCL F Own", true, false);
            'rrps':
                Params := Report.RunRequestPage(Report::"QCL F Own");
            'rrpv':
                Params := Rep.RunRequestPage();
            'rrpx':
                Params := Report.RunRequestPage(Report::"QCL F Own", '');
        end;
        Ran(Form);
    end;

    local procedure Ext(Form: Text; NewPath: Text)
    var
        Rep: Report "QCL F Ext";
    begin
        Start(NewPath, false);
        case Form of
            'var':
                Rep.Run();
            'varm':
                Rep.RunModal();
            'idw':
                Report.Run(Report::"QCL F Ext", true);
            'idwp':
                Report.Run(Report::"QCL F Ext", true, true);
            'modwp':
                Report.RunModal(Report::"QCL F Ext", true, false);
            'rrps':
                Params := Report.RunRequestPage(Report::"QCL F Ext");
            'rrpv':
                Params := Rep.RunRequestPage();
            'rrpx':
                Params := Report.RunRequestPage(Report::"QCL F Ext", '');
        end;
        Ran(Form);
    end;

    local procedure Ran(Form: Text)
    begin
        State.Add('ran');
        if CopyStr(Form, 1, 3) = 'rrp' then
            State.Add('empty=' + Format(Params = '') + ' a=' + Format(StrPos(Params, '>a<') > 0));
    end;

    local procedure Rows(Form: Text; NewPath: Text; Answer: Boolean)
    var
        Rep: Report "QCL F Rows";
        IntRec: Record Integer;
    begin
        Start(NewPath, Answer);
        case Form of
            'rrps':
                Params := Report.RunRequestPage(Report::"QCL F Rows");
            'rrpv':
                Params := Rep.RunRequestPage();
            'run':
                Report.Run(Report::"QCL F Rows");
            'rec':
                Report.Run(Report::"QCL F Rows", true, false, IntRec);
        end;
        State.Add('ran');
    end;

    [RequestPageHandler]
    procedure HOwn(var RP: TestRequestPage "QCL F Own")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if Path = 'ok' then
            RP.OK().Invoke();
        if Path = 'cancel' then
            RP.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HExt(var RP: TestRequestPage "QCL F Ext")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if Path = 'ok' then
            RP.OK().Invoke();
        if Path = 'cancel' then
            RP.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HRows(var RP: TestRequestPage "QCL F Rows")
    begin
        State.Add('h');
        if Path <> 'bare' then
            RP.ChoiceCtl.SetValue('a');
        if (Path = 'ok') or (Path = 'bare') then
            RP.OK().Invoke();
        if Path = 'cancel' then
            RP.Cancel().Invoke();
        State.Add('hEnd');
    end;

    // The report's own trigger.

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Var_OK()
    begin
        Own('var', 'ok');
        Vetoed('h;Q OK;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Var_Cancel()
    begin
        Own('var', 'cancel');
        Vetoed('h;Q Cancel;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Var_Leave()
    begin
        Own('var', 'leave');
        Vetoed('h;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_VarModal_OK()
    begin
        Own('varm', 'ok');
        Vetoed('h;Q OK;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_VarModal_Cancel()
    begin
        Own('varm', 'cancel');
        Vetoed('h;Q Cancel;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_VarModal_Leave()
    begin
        Own('varm', 'leave');
        Vetoed('h;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Window_OK()
    begin
        Own('idw', 'ok');
        Vetoed('h;Q OK;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Window_Cancel()
    begin
        Own('idw', 'cancel');
        Vetoed('h;Q Cancel;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Window_Leave()
    begin
        Own('idw', 'leave');
        Vetoed('h;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Printer_OK()
    begin
        Own('idwp', 'ok');
        Vetoed('h;Q OK;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Printer_Cancel()
    begin
        Own('idwp', 'cancel');
        Vetoed('h;Q Cancel;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Printer_Leave()
    begin
        Own('idwp', 'leave');
        Vetoed('h;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_ModalWindow_OK()
    begin
        Own('modwp', 'ok');
        Vetoed('h;Q OK;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_ModalWindow_Cancel()
    begin
        Own('modwp', 'cancel');
        Vetoed('h;Q Cancel;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_ModalWindow_Leave()
    begin
        Own('modwp', 'leave');
        Vetoed('h;Q Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Request_OK()
    begin
        Own('rrps', 'ok');
        Vetoed('h;Q OK;Q Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Request_Cancel()
    begin
        Own('rrps', 'cancel');
        Vetoed('h;Q Cancel;Q Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_Request_Leave()
    begin
        Own('rrps', 'leave');
        Vetoed('h;Q Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_VarRequest_OK()
    begin
        Own('rrpv', 'ok');
        Vetoed('h;Q OK;Q Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_VarRequest_Cancel()
    begin
        Own('rrpv', 'cancel');
        Vetoed('h;Q Cancel;Q Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_VarRequest_Leave()
    begin
        Own('rrpv', 'leave');
        Vetoed('h;Q Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_SeededRequest_OK()
    begin
        Own('rrpx', 'ok');
        Vetoed('h;Q OK;Q Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_SeededRequest_Cancel()
    begin
        Own('rrpx', 'cancel');
        Vetoed('h;Q Cancel;Q Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HOwn')]
    procedure Own_SeededRequest_Leave()
    begin
        Own('rrpx', 'leave');
        Vetoed('h;Q Cancel;Pre=a;ran;empty=No a=No;');
    end;

    // A report extension's trigger.

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Var_OK()
    begin
        Ext('var', 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Var_Cancel()
    begin
        Ext('var', 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Var_Leave()
    begin
        Ext('var', 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_VarModal_OK()
    begin
        Ext('varm', 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_VarModal_Cancel()
    begin
        Ext('varm', 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_VarModal_Leave()
    begin
        Ext('varm', 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Window_OK()
    begin
        Ext('idw', 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Window_Cancel()
    begin
        Ext('idw', 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Window_Leave()
    begin
        Ext('idw', 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Printer_OK()
    begin
        Ext('idwp', 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Printer_Cancel()
    begin
        Ext('idwp', 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Printer_Leave()
    begin
        Ext('idwp', 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_ModalWindow_OK()
    begin
        Ext('modwp', 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_ModalWindow_Cancel()
    begin
        Ext('modwp', 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_ModalWindow_Leave()
    begin
        Ext('modwp', 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Request_OK()
    begin
        Ext('rrps', 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Request_Cancel()
    begin
        Ext('rrps', 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_Request_Leave()
    begin
        Ext('rrps', 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_VarRequest_OK()
    begin
        Ext('rrpv', 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_VarRequest_Cancel()
    begin
        Ext('rrpv', 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_VarRequest_Leave()
    begin
        Ext('rrpv', 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_SeededRequest_OK()
    begin
        Ext('rrpx', 'ok');
        Vetoed('h;A OK;A Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_SeededRequest_Cancel()
    begin
        Ext('rrpx', 'cancel');
        Vetoed('h;A Cancel;A Cancel;Pre=a;ran;empty=No a=No;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure Ext_SeededRequest_Leave()
    begin
        Ext('rrpx', 'leave');
        Vetoed('h;A Cancel;Pre=a;ran;empty=No a=No;');
    end;

    // A report with a data item: what runs and what RunRequestPage returns.

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_Request_OK_No()
    begin
        Rows('rrps', 'ok', false);
        Vetoed('Init;h;Q OK a;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
        CheckParams(NoOptions());
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_Request_Cancel_No()
    begin
        Rows('rrps', 'cancel', false);
        Vetoed('Init;h;Q Cancel a;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
        CheckParams(NoOptions());
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_Request_Leave_No()
    begin
        Rows('rrps', 'leave', false);
        Vetoed('Init;h;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
        CheckParams(NoOptions());
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_Request_Untouched_No()
    begin
        Rows('rrps', 'bare', false);
        Vetoed('Init;h;Q OK ;hEnd;Q Cancel ;Pre=;PreItem=;Rec1;Rec2;PostItem;Post=;ran;');
        CheckParams(NoOptions());
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_VarRequest_OK_No()
    begin
        Rows('rrpv', 'ok', false);
        Vetoed('Init;h;Q OK a;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
        CheckParams(NoOptions());
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_VarRequest_Cancel_No()
    begin
        Rows('rrpv', 'cancel', false);
        Vetoed('Init;h;Q Cancel a;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
        CheckParams(NoOptions());
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_VarRequest_Leave_No()
    begin
        Rows('rrpv', 'leave', false);
        Vetoed('Init;h;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
        CheckParams(NoOptions());
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_Request_OK_Yes()
    begin
        Rows('rrps', 'ok', true);
        Clean('Init;h;Q OK a;C;hEnd;ran;');
        CheckParams('<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL F Rows" id="99865"><Options><Field name="Choice">a</Field></Options><DataItems><DataItem name="Num">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_Request_Cancel_Yes()
    begin
        Rows('rrps', 'cancel', true);
        Clean('Init;h;Q Cancel a;C;hEnd;ran;');
        CheckParams('');
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_Run_OK_No()
    begin
        Rows('run', 'ok', false);
        Vetoed('Init;h;Q OK a;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_Record_OK_No()
    begin
        Rows('rec', 'ok', false);
        Vetoed('Init;h;Q OK a;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HRows')]
    procedure Rows_Record_Leave_No()
    begin
        Rows('rec', 'leave', false);
        Vetoed('Init;h;hEnd;Q Cancel a;Pre=a;PreItem=;Rec1;Rec2;PostItem;Post=a;ran;');
    end;
}
