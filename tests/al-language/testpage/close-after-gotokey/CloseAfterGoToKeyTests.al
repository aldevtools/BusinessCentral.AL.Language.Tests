// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), SH Trace, "TPG CAM Row"; CloseAfterGoToKeyObjects.al
// BC versions: 27.5+ (values observed on BC 27.5, 28.5 and 29.0, identical on the three)
// Area: what a list with OnAfterGetRecord reads when a TestPage closes after GoToKey went away and back to the row read last
// (al-runner 11547).
// Every cell goes to C (to B with two rows) and back to A. Between or after that: nothing, an action (logs, fails, writes, assigns, updates the page),
// two actions, a write or a value set by the test, a filter, another sort key, a descending order, a field read, a second GoToKey.
// Result: Close after going back reads no row in the three-row cells without a filter or sort of the test. After a filter, a sort on
// another key or a descending order it reads the first row of the new view once (after the filter that row is also the current one).
// OpenEdit, a single-field primary key, OnAfterGetRecord without OnAfterGetCurrRecord.
// With 2, 4, 19 and 25 rows, and after Update(true), SaveRecord or an assignment followed by one of them or by Update(false),
// Close reads no row either.
// Not measured: other row counts, other page types, OpenView, Next, Previous, Last.

codeunit 62859 "TPG LGK Tests"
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

    local procedure InitializeRows(Total: Integer)
    var
        Row: Record "TPG CAM Row";
        Log: Codeunit "SH Trace";
        Index: Integer;
    begin
        Row.DeleteAll();
        Insert('A', 'c');
        Insert('B', 'a');
        if Total > 2 then
            Insert('C', 'b');
        for Index := 4 to Total do
            Insert('D' + Format(100 + Index, 0, 9), 'd');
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
    procedure TestPageCloseAfterGoToKey_Peek_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that only logs, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_Fail_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that raises an error, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        asserterror List.Fail.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.ObserveError('action-error');
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);');
        Observer.Expect('action-error|text', 'TPG LGK stop');
        Observer.Expect('action-error|code', 'TestWrapped:Dialog');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekFail_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), a successful action and then a failing one, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('action2', 'R(A.c);E(A.c);');
        Observer.Expect('action2-error|text', 'TPG LGK stop');
        Observer.Expect('action2-error|code', 'TestWrapped:Dialog');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_FailPeek_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), a failing action and then a successful one, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);');
        Observer.Expect('action-error|text', 'TPG LGK stop');
        Observer.Expect('action-error|code', 'TestWrapped:Dialog');
        Observer.Expect('action2', 'R(A.c);R(B.a);R(C.b);R(A.c);R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_ModifyOwn_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that modifies the row it stands on, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.ModifyOwn.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.m);R(A.m);R(B.a);R(C.b);R(A.m);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'm');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_ModifyOther_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that modifies another row, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.ModifyOther.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.c);R(A.c);R(B.a);R(C.m);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'm');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_AssignOnly_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that assigns a field of Rec without a write, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.AssignOnly.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.u);R(A.u);R(B.a);R(C.b);R(A.u);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'u');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_UpdateFalse_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that runs CurrPage.Update(false), Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.UpdateFalse.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekWriteOwn_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a write of that row by the test, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('write', '');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'q');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekWriteOther_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a write of another row by the test, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('write', '');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'q');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_WriteOwn_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), no action, a write of that row by the test, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('write', '');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'q');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_WritePeek_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), a write of that row by the test, then an action, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('write', '');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.q);R(A.q);R(B.a);R(C.b);R(A.q);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'q');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekFilter_CloseReadsNewViewFirstRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a filter of the test, Close; Close reads the first row of the new view once
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('after', 'R(A.c);R(C.b);');
        Observer.Expect('close', 'R(A.c);closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekSort_CloseReadsNewViewFirstRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a sort of the test on another key, Close; Close reads the first row of the new view once
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('after', 'R(B.a);R(C.b);R(A.c);');
        Observer.Expect('close', 'R(B.a);closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekDesc_CloseReadsNewViewFirstRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a descending order set by the test, Close; Close reads the first row of the new view once
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('after', 'R(C.b);R(B.a);R(A.c);');
        Observer.Expect('close', 'R(C.b);closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekValue_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a field read, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('value', 'c');
        Observer.Expect('after', '');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekTwice_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), two actions, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('action2', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekGoToAway_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then GoToKey away and back, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('away', 'true');
        Observer.Expect('back', 'true');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_NoAction_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), nothing, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekOnC_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action on row C before going back, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-c', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action-on-c', Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('action-on-c', 'R(C.b);R(C.b);E(C.b);R(C.b);R(C.b);R(B.a);R(A.c);');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_WriteOther_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), no action, a write of another row by the test, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('write', '');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Expect('stored-c', 'q');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_ModifyThenPeek_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), a writing action and then one that only logs, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.m);R(A.m);R(B.a);R(C.b);R(A.m);');
        Observer.Expect('action2', 'R(A.m);E(A.m);R(A.m);R(A.m);R(B.a);R(C.b);R(A.m);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'm');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_PeekSetValue_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action, then a value set by the test, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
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
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Row.Get('C');
        Observer.Observe('stored-c', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-c', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('after', '');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 's');
        Observer.Expect('stored-c', 'b');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_Rows2_CloseReadsNoRow()
    // CLAIM: the rows read at each step: a list of two rows: open, GoToKey('B'), GoToKey('A'), an action that only logs, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        InitializeRows(2);
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-away', Format(List.GoToKey('B'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(A.c);');
        Observer.Expect('goto-away', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_Rows4_CloseReadsNoRow()
    // CLAIM: the rows read at each step: a list of four rows: open, GoToKey('C'), GoToKey('A'), an action that only logs, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        InitializeRows(4);
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-away', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(D104.d);R(A.c);');
        Observer.Expect('goto-away', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(D104.d);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_Rows19_CloseReadsNoRow()
    // CLAIM: the rows read at each step: a list of nineteen rows: open, GoToKey('C'), GoToKey('A'), an action that only logs, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        InitializeRows(19);
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-away', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(D104.d);R(D105.d);R(D106.d);R(D107.d);R(D108.d);R(D109.d);R(D110.d);R(D111.d);R(D112.d);R(D113.d);R(D114.d);R(D115.d);R(D116.d);R(D117.d);R(D118.d);R(D119.d);R(A.c);');
        Observer.Expect('goto-away', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(D104.d);R(D105.d);R(D106.d);R(D107.d);R(D108.d);R(D109.d);R(D110.d);R(D111.d);R(D112.d);R(D113.d);R(D114.d);R(D115.d);R(D116.d);R(D117.d);R(D118.d);R(D119.d);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_Rows25_CloseReadsNoRow()
    // CLAIM: the rows read at each step: a list of twenty-five rows: open, GoToKey('C'), GoToKey('A'), an action that only logs, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        InitializeRows(25);
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-away', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.Peek.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(D104.d);R(D105.d);R(D106.d);R(D107.d);R(D108.d);R(D109.d);R(D110.d);R(D111.d);R(D112.d);R(D113.d);R(D114.d);R(D115.d);R(D116.d);R(D117.d);R(D118.d);R(D119.d);R(D120.d);R(A.c);');
        Observer.Expect('goto-away', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);R(A.c);R(A.c);R(B.a);R(C.b);R(D104.d);R(D105.d);R(D106.d);R(D107.d);R(D108.d);R(D109.d);R(D110.d);R(D111.d);R(D112.d);R(D113.d);R(D114.d);R(D115.d);R(D116.d);R(D117.d);R(D118.d);R(D119.d);R(D120.d);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_UpdateTrue_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that runs CurrPage.Update(true), Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-away', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.UpdateTrue.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-away', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.c);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_SaveRecord_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that runs CurrPage.SaveRecord, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-away', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.SaveRecord.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-away', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_AssignUpdateTrue_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that assigns a field and runs CurrPage.Update(true), Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-away', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.AssignUpdateTrue.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-away', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.u);R(A.u);R(B.a);R(C.b);R(A.u);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'u');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_AssignSaveRecord_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that assigns a field and runs CurrPage.SaveRecord, Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-away', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.AssignSaveRecord.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-away', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.u);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'u');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCloseAfterGoToKey_AssignUpdateFalse_CloseReadsNoRow()
    // CLAIM: the rows read at each step: open, GoToKey('C'), GoToKey('A'), an action that assigns a field and runs CurrPage.Update(false), Close; Close reads no row
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Row: Record "TPG CAM Row";
        List: TestPage "TPG LGK List";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('goto-away', Format(List.GoToKey('C'), 0, 9) + Log.Take());
        Observer.Observe('goto-a', Format(List.GoToKey('A'), 0, 9) + Log.Take());
        List.AssignUpdateFalse.Invoke();
        Observer.Observe('action', Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Row.Get('A');
        Observer.Observe('stored-a', Row.Name);
        Observer.Expect('open', 'R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('goto-away', 'true');
        Observer.Expect('goto-a', 'true');
        Observer.Expect('action', 'R(A.c);E(A.c);done;R(A.u);R(A.c);R(B.a);R(C.b);R(A.c);');
        Observer.Expect('close', 'closed;');
        Observer.Expect('stored-a', 'c');
        Observer.Verify();
    end;
}
