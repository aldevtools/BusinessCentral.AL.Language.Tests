// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), SH Trace, "TPG CAM Row"; CloseAfterGoToKeyObjects.al
// BC versions: 27.5+ (values observed on BC 27.5, 28.5 and 29.0, identical on the three)
// Area: what a list with OnAfterGetRecord reads when a TestPage closes after GoToKey went away and back to the row read last
// (al-runner 11547).
// Every cell goes to C and back to A. Between or after that: nothing, an action (logs, fails, writes, assigns, updates the page),
// two actions, a write or a value set by the test, a filter, another sort key, a descending order, a field read, a second GoToKey.
// Result: Close after going back reads no row in the 20 cells without a filter or sort of the test. After a filter, a sort on
// another key or a descending order it reads the first row of the new view once (after the filter that row is also the current one).
// Three rows, OpenEdit, a single-field primary key, OnAfterGetRecord without OnAfterGetCurrRecord.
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

    local procedure Insert(No: Code[10]; Name: Text[30])
    var
        Row: Record "TPG CAM Row";
    begin
        Row."No." := No;
        Row.Name := Name;
        Row.Insert();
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
}
