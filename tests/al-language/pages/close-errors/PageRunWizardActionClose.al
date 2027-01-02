// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application#handler-methods
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table, page, log codeunit and test codeunit in this file.
// Probe (al-runner issue 7480): the close of a NavigatePage run by Page.Run from a Page variable after its PageHandler invoked a
//   footer action twice. CemPageHandlerTests.al covers handlers that invoke no page action.
// BC versions: 27, 28, 29

// local object: the row the wizard deletes after a No
table 68975 "PAG Wiz Close Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

// local object: the trigger log of the wizard
codeunit 68976 "PAG Wiz Close Log"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Reset()
    begin
        Log := '';
    end;

    procedure Add(Line: Text)
    begin
        Log += Line + ';';
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;
}

// local object: a wizard whose OnClosePage asks a Confirm and deletes the row on No, with a footer action the handler invokes
page 68978 "PAG Wiz Close Wizard"
{
    PageType = NavigatePage;
    SourceTable = "PAG Wiz Close Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionNext)
            {
                ApplicationArea = All;
                InFooterBar = true;

                trigger OnAction()
                begin
                    Log.Add('next');
                end;
            }
        }
    }

    var
        Log: Codeunit "PAG Wiz Close Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('query');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
        if not Confirm('Finish later?') then begin
            Rec.Delete();
            Log.Add('deleted');
        end;
        Log.Add('end of close');
    end;
}

codeunit 68977 "PAG Wiz Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PAG Wiz Close Log";
        Ending: Text;

    local procedure Initialize()
    var
        Row: Record "PAG Wiz Close Row";
    begin
        Row.DeleteAll();
        Row."Entry No." := 1;
        Row.Insert();
        Commit();
        Log.Reset();
        ClearLastError();
        Ending := '';
    end;

    local procedure RunWizard()
    var
        Row: Record "PAG Wiz Close Row";
        Wizard: Page "PAG Wiz Close Wizard";
    begin
        Row.Get(1);
        Wizard.SetRecord(Row);
        Wizard.Run();
    end;

    local procedure Rows(): Text
    var
        Row: Record "PAG Wiz Close Row";
    begin
        exit(Format(Row.Count()));
    end;

    [PageHandler]
    procedure NextTwiceHandler(var Wizard: TestPage "PAG Wiz Close Wizard")
    begin
        Wizard.ActionNext.Invoke();
        Wizard.ActionNext.Invoke();
        case Ending of
            'ok':
                Wizard.OK().Invoke();
            'close':
                Wizard.Close();
            'error':
                Error('PAG handler failed');
        end;
    end;

    [ConfirmHandler]
    procedure ReplyNoHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Log.Add('confirm handler');
        Reply := false;
    end;

    [Test]
    [HandlerFunctions('NextTwiceHandler')]
    procedure PageRun_ActionsThenReturn_UnhandledConfirm_RunReturnsAndRowStays()
    // CLAIM: the handler invokes the footer action twice and returns: Page.Run returns without an error, OnClosePage stops at the Confirm
    // and the row is not deleted.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunWizard();
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('log', 'next;next;query;close;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NextTwiceHandler,ReplyNoHandler')]
    procedure PageRun_ActionsThenReturn_ConfirmAnsweredNo_RowDeleted()
    // CLAIM: the control of the test above with a ConfirmHandler that answers No: OnClosePage goes on and deletes the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunWizard();
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('log', 'next;next;query;close;confirm handler;deleted;end of close;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NextTwiceHandler')]
    procedure PageRun_ActionsThenOk_UnhandledConfirm_ErrorReachesCode()
    // CLAIM: the handler invokes the footer action twice and OK: the unhandled Confirm of OnClosePage comes out of Page.Run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Ending := 'ok';
        asserterror RunWizard();
        Observer.Observe('question in text', Format(StrPos(GetLastErrorText(), 'Finish later?') > 0, 0, 9));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('question in text', 'true');
        Observer.Expect('code', 'TestWrapped');
        Observer.Expect('log', 'next;next;query;close;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NextTwiceHandler')]
    procedure PageRun_ActionsThenClose_UnhandledConfirm_ErrorReachesCode()
    // CLAIM: as ActionsThenOk with TestPage.Close() in the handler.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Ending := 'close';
        asserterror RunWizard();
        Observer.Observe('question in text', Format(StrPos(GetLastErrorText(), 'Finish later?') > 0, 0, 9));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('question in text', 'true');
        Observer.Expect('code', 'TestWrapped');
        Observer.Expect('log', 'next;next;query;close;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NextTwiceHandler')]
    procedure PageRun_ActionsThenHandlerError_PageVariableInCalledProcedure_HandlerErrorComesOut()
    // CLAIM: the handler invokes the footer action twice and raises an error while Page.Run runs in a called procedure that holds the page
    // variable: both close triggers run and the handler's error comes out of the call.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Ending := 'error';
        asserterror RunWizard();
        Observer.ObserveError('end');
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Rows());
        Observer.Expect('end|text', 'PAG handler failed');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('log', 'next;next;query;close;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NextTwiceHandler')]
    procedure PageRun_ActionsThenHandlerError_PageVariableInTestProcedure_CloseErrorComesOut()
    // CLAIM: as PageVariableInCalledProcedure_HandlerErrorComesOut with the page variable in the test procedure itself: the error that comes
    // out is the unhandled Confirm of OnClosePage, not the handler's error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "PAG Wiz Close Row";
        Wizard: Page "PAG Wiz Close Wizard";
    begin
        Initialize();
        Ending := 'error';
        Row.Get(1);
        Wizard.SetRecord(Row);
        asserterror Wizard.Run();
        Observer.Observe('question in text', Format(StrPos(GetLastErrorText(), 'Finish later?') > 0, 0, 9));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('log', Log.Take());
        Observer.Expect('question in text', 'true');
        Observer.Expect('code', 'TestWrapped');
        Observer.Expect('log', 'next;next;query;close;');
        Observer.Verify();
    end;
}
