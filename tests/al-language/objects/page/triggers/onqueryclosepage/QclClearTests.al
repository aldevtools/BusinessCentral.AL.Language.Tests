// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert; QclClearFixtures.al
// Probe: al-runner issue 12341. Every expected value was measured on BC 28.5 (standalone app); the pull request run covers 27.5 and 29.0.
// Area: what the named return value of OnQueryClosePage holds after Clear, ClearAll or a call that takes it by reference, on a card
//   (TestPage Close and OK, and RunModal), on a page extension's trigger and on the request page of a report.
//   Clear leaves No and the close is refused; a later ":= true" closes; ClearAll leaves Yes.
//   The request page of an xmlport never asks OnQueryClosePage in a test: without a handler the run fails as unhandled UI; with a
//   handler of the report with the same number it fails as not supported for TestPages.
// Each expected value is the log of the test: the buttons, the triggers that ran, what the trigger held and the errors.

codeunit 99624 "QCL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL State";

    local procedure Start(NewStep: Text)
    var
        Row: Record "QCL Row";
    begin
        State.Start(NewStep);
        if not Row.Get('R1') then begin
            Row.No := 'R1';
            Row.Name := 'one';
            Row.Insert();
        end;
        Commit();
    end;

    local procedure Check(Expected: Text)
    var
        Row: Record "QCL Row";
    begin
        // Start committed this row.
        Row.DeleteAll();
        Commit();
        Assert.AreEqual(Expected, State.Log(), 'log of the close');
    end;

    local procedure Cards(NewStep: Text)
    begin
        Start(NewStep);
        Press('close');
        if not CardTry() then
            State.Add('error=' + GetLastErrorText());
        Press('ok');
        if not CardTry() then
            State.Add('error=' + GetLastErrorText());
    end;

    local procedure Press(Button: Text)
    begin
        State.Add('[' + Button + ']');
        State.SetButton(Button);
    end;

    [TryFunction]
    local procedure CardTry()
    var
        Card: TestPage "QCL Card";
    begin
        Card.OpenEdit();
        if State.Button() = 'ok' then
            Card.OK().Invoke()
        else
            Card.Close();
        State.Add('returned');
        State.Add('open ' + Card.NameCtl.Value());
    end;

    local procedure Hosts(NewStep: Text)
    begin
        Start(NewStep);
        Press('close');
        if not HostTry() then
            State.Add('error=' + GetLastErrorText());
        Press('ok');
        if not HostTry() then
            State.Add('error=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure HostTry()
    var
        Host: TestPage "QCL Host";
    begin
        Host.OpenEdit();
        if State.Button() = 'ok' then
            Host.OK().Invoke()
        else
            Host.Close();
        State.Add('returned');
        State.Add('open ' + Host.NameCtl.Value());
    end;

    local procedure Modals(NewStep: Text)
    begin
        Start(NewStep);
        ModalRun('ok');
        ModalRun('cancel');
        ModalRun('leave');
    end;

    local procedure ModalRun(Button: Text)
    begin
        Press(Button);
        if not ModalTry() then
            State.Add('error=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure ModalTry()
    var
        Row: Record "QCL Row";
        Answer: Action;
    begin
        Row.Get('R1');
        Answer := Page.RunModal(Page::"QCL Card", Row);
        State.Add('answer=' + Format(Answer));
    end;

    local procedure Requests(NewStep: Text; Button: Text)
    begin
        Start(NewStep);
        Press(Button);
        if not RequestTry() then
            State.Add('error=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure RequestTry()
    begin
        Report.RunModal(Report::"QCL Report", true);
        State.Add('done');
    end;

    local procedure Port(NewStep: Text; Button: Text)
    begin
        Start(NewStep);
        Press(Button);
        if not PortTry() then
            State.Add('error=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure PortTry()
    begin
        Xmlport.Run(Xmlport::"QCL Port", true, false);
        State.Add('done');
    end;

    [ModalPageHandler]
    procedure CardHandler(var Card: TestPage "QCL Card")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                Card.OK().Invoke();
            'cancel':
                Card.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure ReportHandler(var Request: TestRequestPage "QCL Report")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                Request.OK().Invoke();
            'cancel':
                Request.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;

    [RequestPageHandler]
    procedure NumberHandler(var Request: TestRequestPage "QCL Port Number")
    begin
        State.Add('handler');
        case State.Button() of
            'ok':
                Request.OK().Invoke();
            'cancel':
                Request.Cancel().Invoke();
        end;
        State.Add('pressed');
    end;


    [Test]
    procedure Card_Clear()
    begin
        Cards('clear');
        Check('[close];QC OK;result=No;returned;error=The TestPage is not open.;[ok];QC OK;result=No;returned;open one;QC OK;result=No;');
    end;

    [Test]
    procedure Card_ClearExit()
    begin
        Cards('clear-exit');
        Check('[close];QC OK;returned;error=The TestPage is not open.;[ok];QC OK;returned;open one;QC OK;');
    end;

    [Test]
    procedure Card_TrueClear()
    begin
        Cards('true-clear');
        Check('[close];QC OK;result=No;returned;error=The TestPage is not open.;[ok];QC OK;result=No;returned;open one;QC OK;result=No;');
    end;

    [Test]
    procedure Card_ClearTrue()
    begin
        Cards('clear-true');
        Check('[close];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;[ok];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;');
    end;

    [Test]
    procedure Card_ClearAll()
    begin
        Cards('clearall');
        Check('[close];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;[ok];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;');
    end;

    [Test]
    procedure Card_GiveTrue()
    begin
        Cards('give-true');
        Check('[close];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;[ok];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;');
    end;

    [Test]
    procedure Card_GiveFalse()
    begin
        Cards('give-false');
        Check('[close];QC OK;result=No;returned;error=The TestPage is not open.;[ok];QC OK;result=No;returned;open one;QC OK;result=No;');
    end;

    [Test]
    procedure Card_GiveNothing()
    begin
        Cards('give-nothing');
        Check('[close];QC OK;given=Yes;result=Yes;CP;returned;error=The TestPage is not open.;[ok];QC OK;given=Yes;result=Yes;CP;returned;error=The TestPage is not open.;');
    end;

    [Test]
    procedure Ext_Clear()
    begin
        Hosts('clear');
        Check('[close];QC OK;result=No;returned;error=The TestPage is not open.;[ok];QC OK;result=No;returned;open one;QC OK;result=No;');
    end;

    [Test]
    procedure Ext_ClearExit()
    begin
        Hosts('clear-exit');
        Check('[close];QC OK;returned;error=The TestPage is not open.;[ok];QC OK;returned;open one;QC OK;');
    end;

    [Test]
    procedure Ext_TrueClear()
    begin
        Hosts('true-clear');
        Check('[close];QC OK;result=No;returned;error=The TestPage is not open.;[ok];QC OK;result=No;returned;open one;QC OK;result=No;');
    end;

    [Test]
    procedure Ext_ClearTrue()
    begin
        Hosts('clear-true');
        Check('[close];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;[ok];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;');
    end;

    [Test]
    procedure Ext_ClearAll()
    begin
        Hosts('clearall');
        Check('[close];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;[ok];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;');
    end;

    [Test]
    procedure Ext_GiveTrue()
    begin
        Hosts('give-true');
        Check('[close];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;[ok];QC OK;result=Yes;CP;returned;error=The TestPage is not open.;');
    end;

    [Test]
    procedure Ext_GiveFalse()
    begin
        Hosts('give-false');
        Check('[close];QC OK;result=No;returned;error=The TestPage is not open.;[ok];QC OK;result=No;returned;open one;QC OK;result=No;');
    end;

    [Test]
    procedure Ext_GiveNothing()
    begin
        Hosts('give-nothing');
        Check('[close];QC OK;given=Yes;result=Yes;CP;returned;error=The TestPage is not open.;[ok];QC OK;given=Yes;result=Yes;CP;returned;error=The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Modal_Clear()
    begin
        Modals('clear');
        Check('[ok];handler;QC LookupOK;result=No;pressed;QC LookupCancel;result=No;answer=None;[cancel];handler;QC LookupCancel;result=No;pressed;QC LookupCancel;result=No;answer=None;[leave];handler;pressed;QC LookupCancel;result=No;answer=None;');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Modal_ClearExit()
    begin
        Modals('clear-exit');
        Check('[ok];handler;QC LookupOK;pressed;QC LookupCancel;answer=None;[cancel];handler;QC LookupCancel;pressed;QC LookupCancel;answer=None;[leave];handler;pressed;QC LookupCancel;answer=None;');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Modal_TrueClear()
    begin
        Modals('true-clear');
        Check('[ok];handler;QC LookupOK;result=No;pressed;QC LookupCancel;result=No;answer=None;[cancel];handler;QC LookupCancel;result=No;pressed;QC LookupCancel;result=No;answer=None;[leave];handler;pressed;QC LookupCancel;result=No;answer=None;');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Modal_ClearTrue()
    begin
        Modals('clear-true');
        Check('[ok];handler;QC LookupOK;result=Yes;CP;pressed;answer=LookupOK;[cancel];handler;QC LookupCancel;result=Yes;CP;pressed;answer=LookupCancel;[leave];handler;pressed;QC LookupCancel;result=Yes;CP;answer=LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Modal_GiveTrue()
    begin
        Modals('give-true');
        Check('[ok];handler;QC LookupOK;result=Yes;CP;pressed;answer=LookupOK;[cancel];handler;QC LookupCancel;result=Yes;CP;pressed;answer=LookupCancel;[leave];handler;pressed;QC LookupCancel;result=Yes;CP;answer=LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Modal_GiveNothing()
    begin
        Modals('give-nothing');
        Check('[ok];handler;QC LookupOK;given=Yes;result=Yes;CP;pressed;answer=LookupOK;[cancel];handler;QC LookupCancel;given=Yes;result=Yes;CP;pressed;answer=LookupCancel;[leave];handler;pressed;QC LookupCancel;given=Yes;result=Yes;CP;answer=LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_Clear_OK()
    begin
        Requests('clear', 'ok');
        Check('[ok];handler;QC OK;result=No;pressed;QC Cancel;result=No;PRE;done;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_Clear_Cancel()
    begin
        Requests('clear', 'cancel');
        Check('[cancel];handler;QC Cancel;result=No;pressed;QC Cancel;result=No;PRE;done;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_Clear_Leave()
    begin
        Requests('clear', 'leave');
        Check('[leave];handler;pressed;QC Cancel;result=No;PRE;done;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_ClearExit_OK()
    begin
        Requests('clear-exit', 'ok');
        Check('[ok];handler;QC OK;pressed;QC Cancel;PRE;done;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_TrueClear_OK()
    begin
        Requests('true-clear', 'ok');
        Check('[ok];handler;QC OK;result=No;pressed;QC Cancel;result=No;PRE;done;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_ClearTrue_OK()
    begin
        Requests('clear-true', 'ok');
        Check('[ok];handler;QC OK;result=Yes;CP;pressed;PRE;done;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_ClearTrue_Cancel()
    begin
        Requests('clear-true', 'cancel');
        Check('[cancel];handler;QC Cancel;result=Yes;CP;pressed;done;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_ClearAll_OK()
    begin
        Requests('clearall', 'ok');
        Check('[ok];handler;QC OK;result=Yes;CP;pressed;PRE;done;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_GiveTrue_OK()
    begin
        Requests('give-true', 'ok');
        Check('[ok];handler;QC OK;result=Yes;CP;pressed;PRE;done;');
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure Report_GiveNothing_OK()
    begin
        Requests('give-nothing', 'ok');
        Check('[ok];handler;QC OK;given=Yes;result=Yes;CP;pressed;PRE;done;');
    end;

    [Test]
    procedure Port_Fall_NoHandler()
    begin
        Port('fall', 'none');
        Check('[none];init;error=Unhandled UI: RequestPage 99620;');
    end;

    [Test]
    [HandlerFunctions('NumberHandler')]
    procedure Port_Fall_OK()
    begin
        Port('fall', 'ok');
        Check('[ok];init;error=The method GetRequestPageForXmlPort is not supported for TestPages.;');
        // A handler that no page calls fails the test, so the report with the same number calls it after the assertion.
        Report.RunModal(Report::"QCL Port Number", true);
    end;
}
