// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), SH Trace, "TPG CAM Row"; ListReadOrderObjects.al
// BC versions: 27.5+ (observed by the corpus CI)
// Area: the rows a list page reads for a TestPage before and after an action (al-runner 11547): after a sort set by the test,
// after Last(), First() and GoToKey, and on a second open of the same page. Also two cells of al-runner 11249: OnClosePage
// raising after a second OnQueryClosePage allowed the close, and what RunModal returns there.
// Not measured: more than three rows, a Code[10] single-field key only, no filters, no other page type.

codeunit 65501 "TPG LRD Tests"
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

    [Test]
    procedure TestPageListReads_Agr_SortDesc_View()
    // CLAIM: the rows a List with OnAfterGetRecord, opened with OpenView, reads when the test sets the sort key and descending order and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrSortDescV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Filter.SetCurrentKey(Name);
        Observer.Observe('step1', Log.Take());
        List.Filter.Ascending(false);
        Observer.Observe('step2', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Agr_SortDesc_Edit()
    // CLAIM: the rows a List with OnAfterGetRecord, opened with OpenEdit, reads when the test sets the sort key and descending order and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrSortDescE";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.Filter.SetCurrentKey(Name);
        Observer.Observe('step1', Log.Take());
        List.Filter.Ascending(false);
        Observer.Observe('step2', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Agr_DescOnly_View()
    // CLAIM: the rows a List with OnAfterGetRecord, opened with OpenView, reads when the test sets descending order only and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrDescOnlyV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Filter.Ascending(false);
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Agr_Last_View()
    // CLAIM: the rows a List with OnAfterGetRecord, opened with OpenView, reads when the test calls Last() and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrLastV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Last();
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Agr_Last_Edit()
    // CLAIM: the rows a List with OnAfterGetRecord, opened with OpenEdit, reads when the test calls Last() and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrLastE";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.Last();
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Agr_LastFirst_View()
    // CLAIM: the rows a List with OnAfterGetRecord, opened with OpenView, reads when the test calls Last() and First() and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrLastFirstV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Last();
        Observer.Observe('step1', Log.Take());
        List.First();
        Observer.Observe('step2', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Agr_GoToC_View()
    // CLAIM: the rows a List with OnAfterGetRecord, opened with OpenView, reads when the test calls GoToKey for the last row and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrGoToCV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GoToKey('C');
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Agr_Plain_View()
    // CLAIM: the rows a List with OnAfterGetRecord, opened with OpenView, reads when the test does nothing more and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrPlainV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Both_SortDesc_View()
    // CLAIM: the rows a List with both read triggers, opened with OpenView, reads when the test sets the sort key and descending order and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD BothSortDescV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Filter.SetCurrentKey(Name);
        Observer.Observe('step1', Log.Take());
        List.Filter.Ascending(false);
        Observer.Observe('step2', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Both_DescOnly_View()
    // CLAIM: the rows a List with both read triggers, opened with OpenView, reads when the test sets descending order only and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD BothDescOnlyV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Filter.Ascending(false);
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Both_Last_View()
    // CLAIM: the rows a List with both read triggers, opened with OpenView, reads when the test calls Last() and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD BothLastV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Last();
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Both_LastFirst_View()
    // CLAIM: the rows a List with both read triggers, opened with OpenView, reads when the test calls Last() and First() and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD BothLastFirstV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Last();
        Observer.Observe('step1', Log.Take());
        List.First();
        Observer.Observe('step2', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Both_GoToC_View()
    // CLAIM: the rows a List with both read triggers, opened with OpenView, reads when the test calls GoToKey for the last row and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD BothGoToCV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GoToKey('C');
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Both_Plain_View()
    // CLAIM: the rows a List with both read triggers, opened with OpenView, reads when the test does nothing more and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD BothPlainV";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_Twice_SamePageAgain()
    // CLAIM: a List no other test opens, opened twice in one test
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD Twice";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('first-open', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('first-action', Log.Take());
        List.Close();
        Observer.Observe('first-close', Log.Take());
        List.OpenView();
        Observer.Observe('second-open', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('second-action', Log.Take());
        List.Close();
        Observer.Observe('second-close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TestPageListReads_TwiceLast_SamePageAgain()
    // CLAIM: a List no other test opens, opened twice in one test with Last() before the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD TwiceLast";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('first-open', Log.Take());
        List.Last();
        List.Peek.Invoke();
        Observer.Observe('first-action', Log.Take());
        List.Close();
        Observer.Observe('first-close', Log.Take());
        List.OpenView();
        Observer.Observe('second-open', Log.Take());
        List.Last();
        List.Peek.Invoke();
        Observer.Observe('second-action', Log.Take());
        List.Close();
        Observer.Observe('second-close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LrdMessageHandler')]
    procedure TestPageListReads_OnClosePageErrorAfterSecondQuery_Edit()
    // CLAIM: on an editable List, OnClosePage raising after the second OnQueryClosePage returned true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD CloseErr";
    begin
        Initialize();
        List.OpenEdit();
        Log.Take();
        Observer.Observe('invoke-ok', Format(TryPeek(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShown(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LrdMessageHandler,LrdModalErrHandler')]
    procedure TestPageListReads_ModalErr_AfterSecondQuery()
    // CLAIM: OnClosePage raising after the second OnQueryClosePage returned true, under Page.RunModal
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Observer.Observe('run-ok', Format(TryRunModalErr()));
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('LrdMessageHandler,LrdModalResultHandler')]
    procedure TestPageListReads_ModalResult_AfterSecondQuery()
    // CLAIM: what a page variable RunModal returns and GetRecord holds after the second OnQueryClosePage returned true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Observer.Observe('run-ok', Format(TryRunModalResult()));
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryPeek(var List: TestPage "TPG LRD CloseErr")
    begin
        List.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryShown(var List: TestPage "TPG LRD CloseErr"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value());
    end;

    [TryFunction]
    local procedure TryRunModalErr()
    var
        List: Page "TPG LRD ModalErr";
        Row: Record "TPG CAM Row";
        Result: Action;
        Log: Codeunit "SH Trace";
    begin
        Result := List.RunModal();
        List.GetRecord(Row);
        Log.Add('result=' + Format(Result) + ' row=' + Row."No.");
    end;

    [TryFunction]
    local procedure TryRunModalResult()
    var
        List: Page "TPG LRD ModalResult";
        Row: Record "TPG CAM Row";
        Result: Action;
        Log: Codeunit "SH Trace";
    begin
        Result := List.RunModal();
        List.GetRecord(Row);
        Log.Add('result=' + Format(Result) + ' row=' + Row."No.");
    end;

    [ModalPageHandler]
    procedure LrdModalErrHandler(var List: TestPage "TPG LRD ModalErr")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Take();
        List.Peek.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure LrdModalResultHandler(var List: TestPage "TPG LRD ModalResult")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Take();
        List.Peek.Invoke();
        Log.Add('H.out');
    end;

    [MessageHandler]
    procedure LrdMessageHandler(Message: Text[1024])
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('M(' + Message + ')');
    end;
}
