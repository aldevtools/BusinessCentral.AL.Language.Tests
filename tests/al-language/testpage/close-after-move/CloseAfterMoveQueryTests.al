// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), SH Trace; CloseAfterMoveObjects.al, CloseAfterMoveQueryObjects.al
// BC versions: 27.5+ (observed by the corpus CI)
// Area: CurrPage.Close() in a list action (al-runner 11249): the second OnQueryClosePage answers true or false after the
// first one raised, on an editable List (OpenEdit, the View action), Page.RunModal, a temporary source, a Worksheet, both
// read triggers, OnClosePage and no read triggers. "TPG CAM More Tests" measures the OpenView List with OnAfterGetRecord.
// A codeunit of its own: every cell here crosses one page shape with both answers, on pages only it declares.

codeunit 65274 "TPG CAM Q Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "TPG CAM Row";
        Log: Codeunit "SH Trace";
    begin
        Row.DeleteAll();
        Insert('A', 'a');
        Insert('B', 'b');
        Insert('C', 'c');
        Commit();
        Log.Reset();
        ClearLastError();
    end;

    local procedure Insert(No: Code[10]; Name: Text[30])
    var
        Row: Record "TPG CAM Row";
    begin
        Row."No." := No;
        Row.Name := Name;
        Row.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Row: Record "TPG CAM Row";
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '.' + Row.Name + ' ';
            until Row.Next() = 0;
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_EdYes_CloseOnly_Edit_ClosedBySecondQuery()
    // CLAIM: on an editable List, opened with OpenEdit, an action that only calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q EdYes";
    begin
        Initialize();
        List.OpenEdit();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeEdYesCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownEdYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_EdYes_Walk_Edit_ClosedBySecondQuery()
    // CLAIM: on an editable List, opened with OpenEdit, an action that walks Rec to the last row and calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q EdYes";
    begin
        Initialize();
        List.OpenEdit();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeEdYesWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownEdYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_EdNo_CloseOnly_Edit_PageStaysOpen()
    // CLAIM: on an editable List, opened with OpenEdit, an action that only calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q EdNo";
    begin
        Initialize();
        List.OpenEdit();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeEdNoCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownEdNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_EdNo_Walk_Edit_PageStaysOpen()
    // CLAIM: on an editable List, opened with OpenEdit, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q EdNo";
    begin
        Initialize();
        List.OpenEdit();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeEdNoWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownEdNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_SwYes_CloseOnly_Switch_ClosedBySecondQuery()
    // CLAIM: on an editable List, opened with OpenEdit and switched with the View action, an action that only calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q SwYes";
    begin
        Initialize();
        List.OpenEdit();
        List.View.Invoke();
        Observer.Observe('editable', Format(List.NameF.Editable()));
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeSwYesCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownSwYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSwYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('editable', 'No');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_SwYes_Walk_Switch_ClosedBySecondQuery()
    // CLAIM: on an editable List, opened with OpenEdit and switched with the View action, an action that walks Rec to the last row and calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q SwYes";
    begin
        Initialize();
        List.OpenEdit();
        List.View.Invoke();
        Observer.Observe('editable', Format(List.NameF.Editable()));
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeSwYesWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownSwYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSwYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('editable', 'No');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_SwNo_CloseOnly_Switch_PageStaysOpen()
    // CLAIM: on an editable List, opened with OpenEdit and switched with the View action, an action that only calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q SwNo";
    begin
        Initialize();
        List.OpenEdit();
        List.View.Invoke();
        Observer.Observe('editable', Format(List.NameF.Editable()));
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeSwNoCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownSwNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSwNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('editable', 'No');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_SwNo_Walk_Switch_PageStaysOpen()
    // CLAIM: on an editable List, opened with OpenEdit and switched with the View action, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q SwNo";
    begin
        Initialize();
        List.OpenEdit();
        List.View.Invoke();
        Observer.Observe('editable', Format(List.NameF.Editable()));
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeSwNoWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownSwNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseSwNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('editable', 'No');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler,CamMdYesCloseOnlyModalHandler')]
    procedure Page_CloseInAction_MdYes_CloseOnly_Modal_ClosedBySecondQuery()
    // CLAIM: on a read-only List, run with Page.RunModal into a ModalPageHandler, an action that only calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Observer.Observe('run-ok', Format(TryRunMdYes()));
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('run-ok', 'Yes');
        Observer.Expect('run|text', 'The TestPage is not open.');
        Observer.Expect('run|code', 'TestPageNotOpened');
        Observer.Expect('log', 'H.in;R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);H.out;H.shown-error The TestPage is not open.;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler,CamMdYesWalkModalHandler')]
    procedure Page_CloseInAction_MdYes_Walk_Modal_ClosedBySecondQuery()
    // CLAIM: on a read-only List, run with Page.RunModal into a ModalPageHandler, an action that walks Rec to the last row and calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Observer.Observe('run-ok', Format(TryRunMdYes()));
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('run-ok', 'Yes');
        Observer.Expect('run|text', 'The TestPage is not open.');
        Observer.Expect('run|code', 'TestPageNotOpened');
        Observer.Expect('log', 'H.in;R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);H.out;H.shown-error The TestPage is not open.;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler,CamMdNoCloseOnlyModalHandler')]
    procedure Page_CloseInAction_MdNo_CloseOnly_Modal_PageStaysOpen()
    // CLAIM: on a read-only List, run with Page.RunModal into a ModalPageHandler, an action that only calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Observer.Observe('run-ok', Format(TryRunMdNo()));
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('run-ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'H.in;R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);H.out;H.shown A.a;Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler,CamMdNoWalkModalHandler')]
    procedure Page_CloseInAction_MdNo_Walk_Modal_PageStaysOpen()
    // CLAIM: on a read-only List, run with Page.RunModal into a ModalPageHandler, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Observer.Observe('run-ok', Format(TryRunMdNo()));
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('run-ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'H.in;R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);H.out;H.shown A.a;Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_TpYes_CloseOnly_ClosedBySecondQuery()
    // CLAIM: on a List on a temporary source, opened with OpenView, an action that only calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q TpYes";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeTpYesCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownTpYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTpYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_TpYes_Walk_ClosedBySecondQuery()
    // CLAIM: on a List on a temporary source, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q TpYes";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeTpYesWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownTpYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTpYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_TpNo_CloseOnly_PageStaysOpen()
    // CLAIM: on a List on a temporary source, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q TpNo";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeTpNoCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownTpNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTpNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_TpNo_Walk_PageStaysOpen()
    // CLAIM: on a List on a temporary source, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q TpNo";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeTpNoWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownTpNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTpNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_WsYes_CloseOnly_Edit_ClosedBySecondQuery()
    // CLAIM: on a Worksheet, opened with OpenEdit, an action that only calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q WsYes";
    begin
        Initialize();
        List.OpenEdit();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeWsYesCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownWsYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseWsYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_WsYes_Walk_Edit_ClosedBySecondQuery()
    // CLAIM: on a Worksheet, opened with OpenEdit, an action that walks Rec to the last row and calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q WsYes";
    begin
        Initialize();
        List.OpenEdit();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeWsYesWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownWsYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseWsYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_WsNo_CloseOnly_Edit_PageStaysOpen()
    // CLAIM: on a Worksheet, opened with OpenEdit, an action that only calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q WsNo";
    begin
        Initialize();
        List.OpenEdit();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeWsNoCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownWsNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseWsNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_WsNo_Walk_Edit_PageStaysOpen()
    // CLAIM: on a Worksheet, opened with OpenEdit, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q WsNo";
    begin
        Initialize();
        List.OpenEdit();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeWsNoWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownWsNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseWsNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_CrYes_CloseOnly_ClosedBySecondQuery()
    // CLAIM: on a List with both read triggers, opened with OpenView, an action that only calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q CrYes";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeCrYesCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownCrYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCrYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_CrYes_Walk_ClosedBySecondQuery()
    // CLAIM: on a List with both read triggers, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q CrYes";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeCrYesWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownCrYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCrYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_CrNo_CloseOnly_PageStaysOpen()
    // CLAIM: on a List with both read triggers, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q CrNo";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeCrNoCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownCrNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCrNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_CrNo_Walk_PageStaysOpen()
    // CLAIM: on a List with both read triggers, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q CrNo";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeCrNoWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownCrNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCrNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_CpYes_CloseOnly_ClosedBySecondQuery()
    // CLAIM: on a List with OnClosePage, opened with OpenView, an action that only calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q CpYes";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeCpYesCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownCpYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCpYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_CpYes_Walk_ClosedBySecondQuery()
    // CLAIM: on a List with OnClosePage, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q CpYes";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeCpYesWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownCpYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCpYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_CpNo_CloseOnly_PageStaysOpen()
    // CLAIM: on a List with OnClosePage, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q CpNo";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeCpNoCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownCpNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCpNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_CpNo_Walk_PageStaysOpen()
    // CLAIM: on a List with OnClosePage, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q CpNo";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeCpNoWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownCpNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCpNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);W(3);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_NrYes_CloseOnly_ClosedBySecondQuery()
    // CLAIM: on a List without read triggers, opened with OpenView, an action that only calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q NrYes";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeNrYesCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownNrYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNrYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_NrYes_Walk_ClosedBySecondQuery()
    // CLAIM: on a List without read triggers, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q NrYes";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeNrYesWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownNrYes(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNrYes(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'W(3);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_NrNo_CloseOnly_PageStaysOpen()
    // CLAIM: on a List without read triggers, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q NrNo";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeNrNoCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownNrNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNrNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamQueryMessageHandler')]
    procedure Page_CloseInAction_NrNo_Walk_PageStaysOpen()
    // CLAIM: on a List without read triggers, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM Q NrNo";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryInvokeNrNoWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownNrNo(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseNrNo(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'W(3);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);Q(A.a x=A.a a=OK);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', 'The page cannot be closed at this time.');
        Observer.Expect('close|code', 'FormCloseNotAllowed');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryShownEdYes(var List: TestPage "TPG CAM Q EdYes"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseEdYes(var List: TestPage "TPG CAM Q EdYes")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownEdNo(var List: TestPage "TPG CAM Q EdNo"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseEdNo(var List: TestPage "TPG CAM Q EdNo")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownSwYes(var List: TestPage "TPG CAM Q SwYes"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseSwYes(var List: TestPage "TPG CAM Q SwYes")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownSwNo(var List: TestPage "TPG CAM Q SwNo"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseSwNo(var List: TestPage "TPG CAM Q SwNo")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownTpYes(var List: TestPage "TPG CAM Q TpYes"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseTpYes(var List: TestPage "TPG CAM Q TpYes")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownTpNo(var List: TestPage "TPG CAM Q TpNo"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseTpNo(var List: TestPage "TPG CAM Q TpNo")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownWsYes(var List: TestPage "TPG CAM Q WsYes"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseWsYes(var List: TestPage "TPG CAM Q WsYes")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownWsNo(var List: TestPage "TPG CAM Q WsNo"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseWsNo(var List: TestPage "TPG CAM Q WsNo")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownCrYes(var List: TestPage "TPG CAM Q CrYes"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseCrYes(var List: TestPage "TPG CAM Q CrYes")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownCrNo(var List: TestPage "TPG CAM Q CrNo"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseCrNo(var List: TestPage "TPG CAM Q CrNo")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownCpYes(var List: TestPage "TPG CAM Q CpYes"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseCpYes(var List: TestPage "TPG CAM Q CpYes")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownCpNo(var List: TestPage "TPG CAM Q CpNo"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseCpNo(var List: TestPage "TPG CAM Q CpNo")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownNrYes(var List: TestPage "TPG CAM Q NrYes"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseNrYes(var List: TestPage "TPG CAM Q NrYes")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownNrNo(var List: TestPage "TPG CAM Q NrNo"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseNrNo(var List: TestPage "TPG CAM Q NrNo")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryInvokeEdYesCloseOnly(var List: TestPage "TPG CAM Q EdYes")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeEdYesWalk(var List: TestPage "TPG CAM Q EdYes")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeEdNoCloseOnly(var List: TestPage "TPG CAM Q EdNo")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeEdNoWalk(var List: TestPage "TPG CAM Q EdNo")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeSwYesCloseOnly(var List: TestPage "TPG CAM Q SwYes")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeSwYesWalk(var List: TestPage "TPG CAM Q SwYes")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeSwNoCloseOnly(var List: TestPage "TPG CAM Q SwNo")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeSwNoWalk(var List: TestPage "TPG CAM Q SwNo")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeMdYesCloseOnly(var List: TestPage "TPG CAM Q MdYes")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeMdYesWalk(var List: TestPage "TPG CAM Q MdYes")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeMdNoCloseOnly(var List: TestPage "TPG CAM Q MdNo")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeMdNoWalk(var List: TestPage "TPG CAM Q MdNo")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeTpYesCloseOnly(var List: TestPage "TPG CAM Q TpYes")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeTpYesWalk(var List: TestPage "TPG CAM Q TpYes")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeTpNoCloseOnly(var List: TestPage "TPG CAM Q TpNo")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeTpNoWalk(var List: TestPage "TPG CAM Q TpNo")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeWsYesCloseOnly(var List: TestPage "TPG CAM Q WsYes")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeWsYesWalk(var List: TestPage "TPG CAM Q WsYes")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeWsNoCloseOnly(var List: TestPage "TPG CAM Q WsNo")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeWsNoWalk(var List: TestPage "TPG CAM Q WsNo")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCrYesCloseOnly(var List: TestPage "TPG CAM Q CrYes")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCrYesWalk(var List: TestPage "TPG CAM Q CrYes")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCrNoCloseOnly(var List: TestPage "TPG CAM Q CrNo")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCrNoWalk(var List: TestPage "TPG CAM Q CrNo")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCpYesCloseOnly(var List: TestPage "TPG CAM Q CpYes")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCpYesWalk(var List: TestPage "TPG CAM Q CpYes")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCpNoCloseOnly(var List: TestPage "TPG CAM Q CpNo")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCpNoWalk(var List: TestPage "TPG CAM Q CpNo")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeNrYesCloseOnly(var List: TestPage "TPG CAM Q NrYes")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeNrYesWalk(var List: TestPage "TPG CAM Q NrYes")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeNrNoCloseOnly(var List: TestPage "TPG CAM Q NrNo")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeNrNoWalk(var List: TestPage "TPG CAM Q NrNo")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryRunMdYes()
    begin
        Page.RunModal(Page::"TPG CAM Q MdYes");
    end;

    [TryFunction]
    local procedure TryRunMdNo()
    begin
        Page.RunModal(Page::"TPG CAM Q MdNo");
    end;

    [TryFunction]
    local procedure TryReadMdYes(var List: TestPage "TPG CAM Q MdYes"; var Shown: Text)
    begin
        Shown := List.NoF.Value() + '.' + List.NameF.Value();
    end;

    [TryFunction]
    local procedure TryReadMdNo(var List: TestPage "TPG CAM Q MdNo"; var Shown: Text)
    begin
        Shown := List.NoF.Value() + '.' + List.NameF.Value();
    end;

    [ModalPageHandler]
    procedure CamMdYesCloseOnlyModalHandler(var List: TestPage "TPG CAM Q MdYes")
    var
        Log: Codeunit "SH Trace";
        Shown: Text;
    begin
        Log.Take();
        Log.Add('H.in');
        if TryInvokeMdYesCloseOnly(List) then
            Log.Add('H.out')
        else
            Log.Add('H.invoke-error ' + GetLastErrorText());
        if TryReadMdYes(List, Shown) then
            Log.Add('H.shown ' + Shown)
        else
            Log.Add('H.shown-error ' + GetLastErrorText());
    end;

    [ModalPageHandler]
    procedure CamMdYesWalkModalHandler(var List: TestPage "TPG CAM Q MdYes")
    var
        Log: Codeunit "SH Trace";
        Shown: Text;
    begin
        Log.Take();
        Log.Add('H.in');
        if TryInvokeMdYesWalk(List) then
            Log.Add('H.out')
        else
            Log.Add('H.invoke-error ' + GetLastErrorText());
        if TryReadMdYes(List, Shown) then
            Log.Add('H.shown ' + Shown)
        else
            Log.Add('H.shown-error ' + GetLastErrorText());
    end;

    [ModalPageHandler]
    procedure CamMdNoCloseOnlyModalHandler(var List: TestPage "TPG CAM Q MdNo")
    var
        Log: Codeunit "SH Trace";
        Shown: Text;
    begin
        Log.Take();
        Log.Add('H.in');
        if TryInvokeMdNoCloseOnly(List) then
            Log.Add('H.out')
        else
            Log.Add('H.invoke-error ' + GetLastErrorText());
        if TryReadMdNo(List, Shown) then
            Log.Add('H.shown ' + Shown)
        else
            Log.Add('H.shown-error ' + GetLastErrorText());
    end;

    [ModalPageHandler]
    procedure CamMdNoWalkModalHandler(var List: TestPage "TPG CAM Q MdNo")
    var
        Log: Codeunit "SH Trace";
        Shown: Text;
    begin
        Log.Take();
        Log.Add('H.in');
        if TryInvokeMdNoWalk(List) then
            Log.Add('H.out')
        else
            Log.Add('H.invoke-error ' + GetLastErrorText());
        if TryReadMdNo(List, Shown) then
            Log.Add('H.shown ' + Shown)
        else
            Log.Add('H.shown-error ' + GetLastErrorText());
    end;

    [MessageHandler]
    procedure CamQueryMessageHandler(Message: Text[1024])
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('M(' + Message + ')');
    end;
}
