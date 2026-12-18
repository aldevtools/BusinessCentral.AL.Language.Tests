// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 88211 to 88243; app A and B objects: tests/al-language-xapp-a/ErqXaObjects.al, tests/al-language-xapp-b/ErqXbObjects.al
// local object: the reports, extensions, subscribers and the log below are under test.
// Probe (al-runner issue 10580, issue 6924): the request page of a reportextension that changes the run, as a matrix of the steps that
//   W3RpExtRequestPage.al (cells 8 to 19) and RpExtBaseLookupAndEvent.al do not measure. Each test logs the order of the triggers and the values they saw.
//   Rows: OnQueryClosePage answering false (base, extension, both; OK and Cancel; handler that closes again or leaves); an error in the OnOpenPage,
//   OnQueryClosePage or OnClosePage of the extension (with a row inserted, with a row inserted and committed before the error); a handler that
//   leaves the page open or raises; a report variable run twice, cleared, or given an extension procedure between the runs; OnAfterGetCurrRecord,
//   OnLookup, OnAssistEdit, OnDrillDown on a control the extension adds, and an action; a report variable handed by var or by value to an event
//   subscriber that calls a procedure of the extension, then run by the caller. One extension and two extensions of one report. Base report in
//   another app than the extensions (ErqRequestPageXApp.al).
//   Compiler facts (must-not-compile): OnInit on the request page of a reportextension and OnAfterLookup in modify() are not valid triggers.
// BC versions: 27 to 29 (CI matrix)

// Request page matrix of a report extension (al-runner issue 10580), main app: an extension of the report of app A, a subscriber, and the tests.

reportextension 88240 "LT ERQ XA ExtM" extends "LT ERQ XA Base"
{
    dataset
    {
        modify(RowItem)
        {
            trigger OnBeforePreDataItem()
            begin
                Read('m BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(ExtMOpts)
                {
                    field(ExtMCtl; ExtValM)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Log.Add('m validate ' + Format(ExtValM));
                            Touch('Valid');
                        end;
                    }
                }
            }
            modify(BaseCtl)
            {
                trigger OnAfterValidate()
                begin
                    Log.Add('m aftervalidate base=' + Format(BaseVal));
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Read('m open');
            OpenedM := true;
            Touch('Open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Read('m queryclose ' + Format(CloseAction));
            Touch('Query');
            exit(not Log.IsOn('m:false' + Format(CloseAction)));
        end;

        trigger OnClosePage()
        begin
            Read('m close');
            Touch('Close');
        end;
    }

    trigger OnPreReport()
    begin
        Read('m PreReport');
    end;

    procedure SetExtMValue(NewVal: Integer)
    begin
        ExtValM := NewVal;
        ExplicitM := true;
        Log.Add('m set explicit ' + Format(NewVal));
    end;

    local procedure Read(Where: Text)
    begin
        Log.Add(Where + ' opened=' + Format(OpenedM) + ' ext=' + Format(ExtValM) + ' explicit=' + Format(ExplicitM) + ' base=' + Format(BaseVal));
    end;

    local procedure Touch(Where: Text)
    var
        Row: Record "LT ERQ XA Row";
    begin
        if Log.IsOn('m:ins' + Where) then begin
            Row.Id := Row.Count() + 1;
            Row.Insert();
        end;
        if Log.IsOn('m:commit' + Where) then
            Commit();
        if Log.IsOn('m:err' + Where) then
            Error('m error in ' + Where);
    end;

    protected var
        ExtValM: Integer;
        LkValM: Text[30];
        AsValM: Text[30];
        DdValM: Text[30];
        OpenedM: Boolean;
        ExplicitM: Boolean;

    var
        Log: Codeunit "LT ERQ XA Log";
}

codeunit 88241 "LT ERQ XM Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT ERQ XA Caller", 'OnBeforeRun', '', false, false)]
    local procedure OnBeforeRunSub(var Rep: Report "LT ERQ XA Base")
    begin
        Log.Add('sub m OnBeforeRun');
        if Log.IsOn('sub:m') then
            Rep.SetExtMValue(33);
    end;

    var
        Log: Codeunit "LT ERQ XA Log";
}

codeunit 88242 "LT ERQ XApp"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ XA Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ XA Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure Finish()
    var
        Row: Record "LT ERQ XA Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ XA Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ XA Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ XA Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HSetOk')]
    procedure XApp_ExtA_ExtB_ExtM_SetValues_OK()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_ExtA_ExtB_ExtM_OK()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure XApp_ExtA_ExtB_ExtM_Cancel()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOkThenCancel')]
    procedure XApp_ExtM_QueryFalse_OK_HandlerOkThenCancel()
    begin
        Seed();
        Log.Flag('m:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOkThenCancel')]
    procedure XApp_ExtB_QueryFalse_OK_HandlerOkThenCancel()
    begin
        Seed();
        Log.Flag('b:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_ExtB_ErrorOpen_OK()
    begin
        Seed();
        Log.Flag('b:errOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ XA Base");
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_ExtB_ErrorOpen_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('b:errOpen', true);
        Log.Flag('b:insOpen', true);
        Log.Flag('b:commitOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ XA Base");
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_ExtM_ErrorClose_OK()
    begin
        Seed();
        Log.Flag('m:errClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ XA Base");
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_ExtM_ErrorClose_OK_Inserted()
    begin
        Seed();
        Log.Flag('m:errClose', true);
        Log.Flag('m:insClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ XA Base");
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_ExtA_ErrorQuery_OK()
    begin
        Seed();
        Log.Flag('a:errQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ XA Base");
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure XApp_ExtB_ErrorClose_Cancel()
    begin
        Seed();
        Log.Flag('b:errClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ XA Base");
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_ExtM_ErrorClose_OK_RunRequestPage()
    var
        Parameters: Text;
    begin
        Seed();
        Log.Flag('m:errClose', true);
        ClearLastError();
        asserterror Parameters := Report.RunRequestPage(Report::"LT ERQ XA Base");
        Observer.ObserveError('run');
        Finish();
    end;


    local procedure Show(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        Log.Add('h extA=[' + RP.ExtACtl.Value() + '] extB=[' + RP.ExtBCtl.Value() + '] extM=[' + RP.ExtMCtl.Value() + '] base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        RP.ExtACtl.SetValue(11);
        RP.ExtBCtl.SetValue(12);
        RP.ExtMCtl.SetValue(13);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;
}

codeunit 88243 "LT ERQ XApp Transfer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ XA Log";
        Observer: Codeunit "Probe Observer";
        Caller: Codeunit "LT ERQ XA Caller";

    local procedure Seed()
    var
        Row: Record "LT ERQ XA Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure Finish()
    var
        Row: Record "LT ERQ XA Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_Transfer_SubscriberInB_CallsExtBProcedure()
    begin
        Seed();
        Log.Flag('sub:b', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEvent()));
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_Transfer_SubscriberInMain_CallsExtMProcedure()
    begin
        Seed();
        Log.Flag('sub:m', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEvent()));
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_Transfer_SubscribersInBAndMain()
    begin
        Seed();
        Log.Flag('sub:b', true);
        Log.Flag('sub:m', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEvent()));
        Observer.ObserveError('run');
        Finish();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure XApp_Transfer_NoSubscriberActive()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEvent()));
        Observer.ObserveError('run');
        Finish();
    end;

    [TryFunction]
    local procedure TryRunWithEvent()
    begin
        Caller.RunWithEvent();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        Log.Add('h extA=[' + RP.ExtACtl.Value() + '] extB=[' + RP.ExtBCtl.Value() + '] extM=[' + RP.ExtMCtl.Value() + '] base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        RP.ExtACtl.SetValue(11);
        RP.ExtBCtl.SetValue(12);
        RP.ExtMCtl.SetValue(13);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ XA Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;
}
