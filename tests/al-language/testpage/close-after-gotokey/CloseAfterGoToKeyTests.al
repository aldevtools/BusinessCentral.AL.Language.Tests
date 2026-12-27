// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), SH Trace, "TPG CAM Row"; CloseAfterGoToKeyObjects.al
// BC versions: 27.5+ (observed by the corpus CI)
// Area: what a list with OnAfterGetRecord reads when a TestPage closes after GoToKey went away and back to the row read last
// (al-runner 11547).
// Every cell goes to C and back to A. Between or after that: nothing, an action (logs, fails, writes, assigns, updates the page),
// two actions, a write or a value set by the test, a filter, another sort key, a descending order, a field read, a second GoToKey.
// Three rows, OpenEdit, a single-field primary key, OnAfterGetRecord without OnAfterGetCurrRecord.
// Not measured: other row counts, other page types, OpenView, Next, Previous, Last.

codeunit 64304 "TPG LGK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "TPG CAM Row";
        Log: Codeunit "SH Trace";
    begin
        Row.DeleteAll();
        Insert('A', 'c');
        Insert('B', 'a');
        Insert('C', 'b');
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

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK Peek")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK Fail")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekFail")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK FailPeek")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK ModifyOwn")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK ModifyOther")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK AssignOnly")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK UpdateFalse")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekWriteOwn")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekWriteOther")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK WriteOwn")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK WritePeek")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekFilter")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekSort")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekDesc")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekValue")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekTwice")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekGoToAway")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK NoAction")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekOnC")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK WriteOther")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK ModifyThenPeek")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "TPG LGK PeekSetValue")
    begin
        List.Close();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_Peek()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that only logs, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK Peek";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_Fail()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that raises an error, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK Fail";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        asserterror List.Fail.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.ObserveError('action-error');
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekFail()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), a successful action and then a failing one, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekFail";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        asserterror List.Fail.Invoke();
        Observer.Observe('action2', Log.Take());
        Observer.ObserveError('action2-error');
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_FailPeek()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), a failing action and then a successful one, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK FailPeek";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        asserterror List.Fail.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.ObserveError('action-error');
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_ModifyOwn()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that modifies the row it stands on, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK ModifyOwn";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.ModifyOwn.Invoke();
        Observer.Observe('action', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_ModifyOther()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that modifies another row, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK ModifyOther";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.ModifyOther.Invoke();
        Observer.Observe('action', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_AssignOnly()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that assigns a field of Rec without a write, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK AssignOnly";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.AssignOnly.Invoke();
        Observer.Observe('action', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_UpdateFalse()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that runs CurrPage.Update(false), Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK UpdateFalse";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.UpdateFalse.Invoke();
        Observer.Observe('action', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekWriteOwn()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a write of that row by the test, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekWriteOwn";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Row.Get('A');
        Row.Name := 'q';
        Row.Modify();
        Observer.Observe('write', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekWriteOther()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a write of another row by the test, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekWriteOther";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Row.Get('C');
        Row.Name := 'q';
        Row.Modify();
        Observer.Observe('write', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_WriteOwn()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), no action, a write of that row by the test, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK WriteOwn";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        Row.Get('A');
        Row.Name := 'q';
        Row.Modify();
        Observer.Observe('write', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_WritePeek()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), a write of that row by the test, then an action, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK WritePeek";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        Row.Get('A');
        Row.Name := 'q';
        Row.Modify();
        Observer.Observe('write', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekFilter()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a filter of the test, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekFilter";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.Filter.SetFilter("No.", '<>B');
        Observer.Observe('after', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekSort()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a sort of the test on another key, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekSort";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.Filter.SetCurrentKey(Name);
        Observer.Observe('after', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekDesc()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a descending order set by the test, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekDesc";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.Filter.Ascending(false);
        Observer.Observe('after', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekValue()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a field read, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekValue";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('value', List.NameF.Value());
        Observer.Observe('after', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekTwice()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), two actions, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekTwice";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekGoToAway()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then GoToKey away and back, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekGoToAway";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('away', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('back', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_NoAction()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), nothing, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK NoAction";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekOnC()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action on row C before going back, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekOnC";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action-on-c', Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_WriteOther()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), no action, a write of another row by the test, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK WriteOther";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        Row.Get('C');
        Row.Name := 'q';
        Row.Modify();
        Observer.Observe('write', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_ModifyThenPeek()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), a writing action and then one that only logs, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK ModifyThenPeek";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.ModifyOwn.Invoke();
        Observer.Observe('action', Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action2', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekSetValue()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a value set by the test, Close
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK PeekSetValue";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.NameF.SetValue('s');
        Observer.Observe('after', Log.Take());
        if not TryClose(List) then
            Observer.ObserveError('close-error');
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Finish();
    end;
}
