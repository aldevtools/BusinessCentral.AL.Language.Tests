// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), SH Trace, "TPG CAM Row"; ListReadOrderObjects.al
// BC versions: 27.5+ (observed by the corpus CI)
// Area: the rows a list page reads for a TestPage before and after an action (al-runner 11547): after a sort set by the test,
// after Last(), First(), GoToKey and Next(), before a field read, and on a second open of the same page. Also two cells of al-runner 11249: OnClosePage
// raising after a second OnQueryClosePage allowed the close, and what a page variable's RunModal returns after such a close
// with an OnClosePage that does not raise.
// Not measured: more than five rows, filters, other page types, multi-field keys.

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

    local procedure InitializeRows2()
    var
        Row: Record "TPG CAM Row";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Row.Get('C');
        Row.Delete();
        Commit();
        Log.Reset();
    end;

    local procedure InitializeRows5()
    var
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Insert('D', 'd');
        Insert('E', 'e');
        Commit();
        Log.Reset();
    end;

    local procedure Reshuffle()
    var
        Row: Record "TPG CAM Row";
    begin
        Row.DeleteAll();
        Insert('A', 'b');
        Insert('B', 'c');
        Insert('C', 'a');
        Commit();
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
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', 'R(A.a);R(B.b);R(C.c);');
        Observer.Expect('step2', 'R(C.c);R(B.b);R(A.a);');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Expect('action2', 'R(C.c);E(C.c);R(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Verify();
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
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', 'R(A.a);R(B.b);R(C.c);');
        Observer.Expect('step2', 'R(C.c);R(B.b);R(A.a);');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Expect('action2', 'R(C.c);E(C.c);R(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', 'R(C.c);R(B.b);R(A.a);');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', '');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Expect('action2', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Verify();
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
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', '');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Expect('action2', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', '');
        Observer.Expect('step2', '');
        Observer.Expect('action', 'R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('shown', 'A');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', '');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('shown', 'A');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a);');
        Observer.Expect('step1', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(A.a);C(A.a);');
        Observer.Expect('step2', 'R(C.c);R(B.b);R(A.a);R(C.c);R(C.c);R(C.c);C(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c);R(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);R(C.c);R(C.c);C(C.c);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a);');
        Observer.Expect('step1', 'R(C.c);R(B.b);R(A.a);R(C.c);R(C.c);C(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);R(C.c);C(C.c);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a);');
        Observer.Expect('step1', 'R(C.c);R(C.c);C(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);R(C.c);C(C.c);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a);');
        Observer.Expect('step1', 'R(C.c);R(C.c);C(C.c);');
        Observer.Expect('step2', 'R(A.a);R(A.a);C(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a);');
        Observer.Expect('shown', 'A');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a);');
        Observer.Expect('step1', 'R(B.b);R(B.b);C(B.b);R(C.c);R(C.c);C(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);R(C.c);C(C.c);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a);');
        Observer.Expect('shown', 'A');
        Observer.Expect('shown-log', '');
        Observer.Verify();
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
        Observer.Expect('first-open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('first-action', 'R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('first-close', '');
        Observer.Expect('second-open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('second-action', 'R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('second-close', '');
        Observer.Verify();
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
        Observer.Expect('first-open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('first-action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('first-close', 'R(C.c);');
        Observer.Expect('second-open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('second-action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('second-close', 'R(C.c);');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Agr_MixedKey()
    // CLAIM: on rows whose Name order differs from the No. order, a List with OnAfterGetRecord whose sort key the test set to Name
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrMixKey";
    begin
        Initialize();
        Reshuffle();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Filter.SetCurrentKey(Name);
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Expect('open', 'R(A.b);R(B.c);R(C.a);R(A.b);');
        Observer.Expect('step1', 'R(C.a);R(A.b);R(B.c);');
        Observer.Expect('action', 'R(C.a);R(C.a);E(C.a);R(C.a);R(C.a);R(C.a);R(A.b);R(B.c);R(C.a);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Agr_MixedKeyDesc()
    // CLAIM: on rows whose Name order differs from the No. order, a List with OnAfterGetRecord whose sort key the test set to Name descending
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrMixKeyDesc";
    begin
        Initialize();
        Reshuffle();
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
        Observer.Expect('open', 'R(A.b);R(B.c);R(C.a);R(A.b);');
        Observer.Expect('step1', 'R(C.a);R(A.b);R(B.c);');
        Observer.Expect('step2', 'R(B.c);R(A.b);R(C.a);');
        Observer.Expect('action', 'R(B.c);R(B.c);E(B.c);R(B.c);R(B.c);R(B.c);R(A.b);R(C.a);R(B.c);');
        Observer.Expect('shown', 'B');
        Observer.Expect('shown-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Both_MixedKey()
    // CLAIM: on rows whose Name order differs from the No. order, a List with both read triggers whose sort key the test set to Name
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD BothMixKey";
    begin
        Initialize();
        Reshuffle();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Filter.SetCurrentKey(Name);
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        Observer.Expect('open', 'R(A.b);R(B.c);R(C.a);R(A.b);R(A.b);C(A.b);');
        Observer.Expect('step1', 'R(C.a);R(A.b);R(B.c);R(C.a);R(C.a);R(C.a);C(C.a);');
        Observer.Expect('action', 'R(C.a);E(C.a);R(C.a);R(C.a);R(C.a);R(A.b);R(B.c);R(C.a);R(C.a);R(C.a);C(C.a);');
        Observer.Expect('shown', 'C');
        Observer.Expect('shown-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Both_MixedKeyDesc()
    // CLAIM: on rows whose Name order differs from the No. order, a List with both read triggers whose sort key the test set to Name descending
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD BothMixKeyDesc";
    begin
        Initialize();
        Reshuffle();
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
        Observer.Expect('open', 'R(A.b);R(B.c);R(C.a);R(A.b);R(A.b);C(A.b);');
        Observer.Expect('step1', 'R(C.a);R(A.b);R(B.c);R(C.a);R(C.a);R(C.a);C(C.a);');
        Observer.Expect('step2', 'R(B.c);R(A.b);R(C.a);R(B.c);R(B.c);R(B.c);C(B.c);');
        Observer.Expect('action', 'R(B.c);E(B.c);R(B.c);R(B.c);R(B.c);R(A.b);R(C.a);R(B.c);R(B.c);R(B.c);C(B.c);');
        Observer.Expect('shown', 'B');
        Observer.Expect('shown-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Agr_GoToB()
    // CLAIM: the rows a List with OnAfterGetRecord reads when the test calls GoToKey for the middle row and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrGoToB";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GoToKey('B');
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', '');
        Observer.Expect('action', 'R(B.b);R(B.b);E(B.b);R(B.b);R(B.b);R(C.c);R(B.b);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Agr_Next()
    // CLAIM: the rows a List with OnAfterGetRecord reads when the test calls Next() and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrNext";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Next();
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', '');
        Observer.Expect('action', 'R(B.b);R(B.b);E(B.b);R(B.b);R(B.b);R(C.c);R(B.b);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Agr_LastRead()
    // CLAIM: the rows a List with OnAfterGetRecord reads when the test calls Last() and reads a field and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrLastRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Last();
        Observer.Observe('step1', Log.Take());
        Observer.Observe('value', List.NoF.Value());
        Observer.Observe('value-log', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', '');
        Observer.Expect('value', 'C');
        Observer.Expect('value-log', '');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Agr_SortDescRead()
    // CLAIM: the rows a List with OnAfterGetRecord reads when the test sets the sort key and descending order and reads a field and then invokes an action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD AgrSortDescRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Filter.SetCurrentKey(Name);
        Observer.Observe('step1', Log.Take());
        List.Filter.Ascending(false);
        Observer.Observe('step2', Log.Take());
        Observer.Observe('value', List.NoF.Value());
        Observer.Observe('value-log', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('step1', 'R(A.a);R(B.b);R(C.c);');
        Observer.Expect('step2', 'R(C.c);R(B.b);R(A.a);');
        Observer.Expect('value', 'C');
        Observer.Expect('value-log', '');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c);R(C.c);R(C.c);R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_SamePage_FirstTest()
    // CLAIM: the first of two consecutive tests that open the same page
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD SameInTwo";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_SamePage_SecondTest()
    // CLAIM: run right after SamePage_FirstTest, the second test that opens the same page
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD SameInTwo";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LrdClosingSeedHandler')]
    procedure TestPageListReads_ClosingModal_ThenTwoOpens_SameTest()
    // CLAIM: two lists no other test opens, opened one after the other behind a Page.RunModal whose action calls CurrPage.Close()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        First: TestPage "TPG LRD ClosingAfterA";
        Second: TestPage "TPG LRD ClosingAfterB";
    begin
        Initialize();
        Page.RunModal(Page::"TPG LRD ClosingSeed");
        Observer.Observe('modal', Log.Take());
        First.OpenView();
        Observer.Observe('first-open', Log.Take());
        Second.OpenView();
        Observer.Observe('second-open', Log.Take());
        Observer.Expect('modal', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);E(A.a);R(A.a);H.out;');
        Observer.Expect('first-open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('second-open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LrdClosingSplitSeedHandler')]
    procedure TestPageListReads_ClosingModal_Before()
    // CLAIM: a test that ends after a Page.RunModal whose action calls CurrPage.Close()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.RunModal(Page::"TPG LRD ClosingSplitSeed");
        Observer.Observe('modal', Log.Take());
        Observer.Expect('modal', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);E(A.a);R(A.a);H.out;');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_ClosingModal_NextTest()
    // CLAIM: run right after ClosingModal_Before, a test that opens a list no other test opens after one that ran Page.RunModal whose action calls CurrPage.Close()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD ClosingNext";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LrdStayingSeedHandler')]
    procedure TestPageListReads_StayingModal_ThenTwoOpens_SameTest()
    // CLAIM: two lists no other test opens, opened one after the other behind a Page.RunModal whose action leaves it open
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        First: TestPage "TPG LRD StayingAfterA";
        Second: TestPage "TPG LRD StayingAfterB";
    begin
        Initialize();
        Page.RunModal(Page::"TPG LRD StayingSeed");
        Observer.Observe('modal', Log.Take());
        First.OpenView();
        Observer.Observe('first-open', Log.Take());
        Second.OpenView();
        Observer.Observe('second-open', Log.Take());
        Observer.Expect('modal', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);H.out;');
        Observer.Expect('first-open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('second-open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LrdStayingSplitSeedHandler')]
    procedure TestPageListReads_StayingModal_Before()
    // CLAIM: a test that ends after a Page.RunModal whose action leaves it open
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.RunModal(Page::"TPG LRD StayingSplitSeed");
        Observer.Observe('modal', Log.Take());
        Observer.Expect('modal', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);E(A.a);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);H.out;');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_StayingModal_NextTest()
    // CLAIM: run right after StayingModal_Before, a test that opens a list no other test opens after one that ran Page.RunModal whose action leaves it open
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD StayingNext";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Verify();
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
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryClose(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Expect('invoke-ok', 'No');
        Observer.Expect('invoke|text', 'One or more errors occurred while closing the page.\\close page');
        Observer.Expect('invoke|code', 'TestWrapped');
        Observer.Expect('action', 'R(A.a);Q(OK);M(query close);E(A.a);R(A.a);Q(OK);X;');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Verify();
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
        // RunModal did not raise: run|text and run|code are what the handler's refused read of the closed page left behind.
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Expect('run-ok', 'Yes');
        Observer.Expect('run|text', 'The TestPage is not open.');
        Observer.Expect('run|code', 'TestPageNotOpened');
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);Q(OK);M(query close);E(A.a);R(A.a);Q(OK);X;H.invoke-error One or more errors occurred while closing the page.\\close page;H.shown-error The TestPage is not open.;');
        Observer.Verify();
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
        // RunModal did not raise: run|text and run|code are what the handler's refused read of the closed page left behind.
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Expect('run-ok', 'Yes');
        Observer.Expect('run|text', 'The TestPage is not open.');
        Observer.Expect('run|code', 'TestPageNotOpened');
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);Q(OK);M(query close);E(A.a);R(A.a);Q(OK);X;H.out;H.shown-error The TestPage is not open.;result=OK row=A;');
        Observer.Verify();
    end;

    [TryFunction]

    [Test]
    procedure TestPageListReads_Rows2_Last()
    // CLAIM: the same reads as Agr_Last_View on two rows
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD Rows2Last";
    begin
        InitializeRows2();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Last();
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(A.a);');
        Observer.Expect('step1', '');
        Observer.Expect('action', 'R(B.b);R(B.b);E(B.b);R(B.b);R(B.b);R(A.a);');
        Observer.Expect('shown', 'B');
        Observer.Expect('shown-log', '');
        Observer.Expect('action2', 'R(B.b);R(B.b);E(B.b);R(B.b);R(B.b);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Rows5_Last()
    // CLAIM: the same reads as Agr_Last_View on five rows
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD Rows5Last";
    begin
        InitializeRows5();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.Last();
        Observer.Observe('step1', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown', List.NoF.Value());
        Observer.Observe('shown-log', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(D.d);R(E.e);R(A.a);');
        Observer.Expect('step1', '');
        Observer.Expect('action', 'R(E.e);R(E.e);E(E.e);R(E.e);R(E.e);R(D.d);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('shown', 'E');
        Observer.Expect('shown-log', '');
        Observer.Expect('action2', 'R(E.e);R(E.e);E(E.e);R(E.e);R(E.e);R(D.d);R(C.c);R(B.b);R(A.a);');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Rows2_SortDesc()
    // CLAIM: the same reads as Agr_SortDesc_View on two rows
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD Rows2SortDesc";
    begin
        InitializeRows2();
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
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(A.a);');
        Observer.Expect('step1', 'R(A.a);R(B.b);');
        Observer.Expect('step2', 'R(B.b);R(A.a);');
        Observer.Expect('action', 'R(B.b);R(B.b);E(B.b);R(B.b);R(B.b);R(B.b);R(A.a);R(B.b);');
        Observer.Expect('shown', 'B');
        Observer.Expect('shown-log', '');
        Observer.Expect('action2', 'R(B.b);E(B.b);R(B.b);R(B.b);R(B.b);R(A.a);R(B.b);');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageListReads_Rows5_SortDesc()
    // CLAIM: the same reads as Agr_SortDesc_View on five rows
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG LRD Rows5SortDesc";
    begin
        InitializeRows5();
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
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(D.d);R(E.e);R(A.a);');
        Observer.Expect('step1', 'R(A.a);R(B.b);R(C.c);R(D.d);R(E.e);');
        Observer.Expect('step2', 'R(E.e);R(D.d);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('action', 'R(E.e);R(E.e);E(E.e);R(E.e);R(E.e);R(E.e);R(D.d);R(C.c);R(B.b);R(A.a);R(E.e);');
        Observer.Expect('shown', 'E');
        Observer.Expect('shown-log', '');
        Observer.Expect('action2', 'R(E.e);E(E.e);R(E.e);R(E.e);R(E.e);R(D.d);R(C.c);R(B.b);R(A.a);R(E.e);');
        Observer.Verify();
    end;

    local procedure TryPeek(var List: TestPage "TPG LRD CloseErr")
    begin
        List.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LRD CloseErr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShown(var List: TestPage "TPG LRD CloseErr"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value());
    end;

    [TryFunction]
    local procedure TryRunModalErr()
    begin
        Page.RunModal(Page::"TPG LRD ModalErr");
    end;

    [TryFunction]
    local procedure TryInvokeModalErr(var List: TestPage "TPG LRD ModalErr")
    begin
        List.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryReadModalErr(var List: TestPage "TPG LRD ModalErr"; var Shown: Text)
    begin
        Shown := List.NoF.Value();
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

    [TryFunction]
    local procedure TryInvokeModalResult(var List: TestPage "TPG LRD ModalResult")
    begin
        List.Peek.Invoke();
    end;

    [TryFunction]
    local procedure TryReadModalResult(var List: TestPage "TPG LRD ModalResult"; var Shown: Text)
    begin
        Shown := List.NoF.Value();
    end;

    [ModalPageHandler]
    procedure LrdClosingSeedHandler(var List: TestPage "TPG LRD ClosingSeed")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.Peek.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure LrdClosingSplitSeedHandler(var List: TestPage "TPG LRD ClosingSplitSeed")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.Peek.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure LrdStayingSeedHandler(var List: TestPage "TPG LRD StayingSeed")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.Peek.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure LrdStayingSplitSeedHandler(var List: TestPage "TPG LRD StayingSplitSeed")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.Peek.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure LrdModalErrHandler(var List: TestPage "TPG LRD ModalErr")
    var
        Log: Codeunit "SH Trace";
        Shown: Text;
    begin
        Log.Add('H.in');
        if TryInvokeModalErr(List) then
            Log.Add('H.out')
        else
            Log.Add('H.invoke-error ' + GetLastErrorText());
        if TryReadModalErr(List, Shown) then
            Log.Add('H.shown ' + Shown)
        else
            Log.Add('H.shown-error ' + GetLastErrorText());
    end;

    [ModalPageHandler]
    procedure LrdModalResultHandler(var List: TestPage "TPG LRD ModalResult")
    var
        Log: Codeunit "SH Trace";
        Shown: Text;
    begin
        Log.Add('H.in');
        if TryInvokeModalResult(List) then
            Log.Add('H.out')
        else
            Log.Add('H.invoke-error ' + GetLastErrorText());
        if TryReadModalResult(List, Shown) then
            Log.Add('H.shown ' + Shown)
        else
            Log.Add('H.shown-error ' + GetLastErrorText());
    end;

    [MessageHandler]
    procedure LrdMessageHandler(Message: Text[1024])
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('M(' + Message + ')');
    end;
}
