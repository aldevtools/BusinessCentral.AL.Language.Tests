// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), SH Trace; CloseAfterMoveObjects.al, CloseAfterMoveMoreObjects.al
// BC versions: 27.5+ (observed by the corpus CI)
// Area: CurrPage.Close() in a list action (al-runner 11249), the shapes "TPG CAM Tests" keeps fixed: what the action does
// after the call, an error in OnQueryClosePage, a SourceTableView, a FlowField, a sort key set by the test and Page.Run.
// Later cells: the error on an editable List (OpenEdit, the View action, Page.RunModal), a Worksheet, a temporary source,
// both read triggers, OnClosePage, and an OnQueryClosePage that raises only once. Rec deleted, cleared or given another key
// after the call on an editable List, a Worksheet, a temporary source and the read-only List; a delete of the shown row also
// with the last row shown and with one row in the table.
// Not measured (kept fixed in every cell): a Code[10] single-field key; no OpenNew or lookup; no OnFindRecord or
// OnNextRecord, page part, page extension, subscriber, tree, SetAscending or user filter. A move to another row under a
// descending order is measured by Walk only. The dimensions are not fully crossed. A second codeunit beside
// "TPG CAM Tests", which has 92 tests of its own.

codeunit 65271 "TPG CAM More Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "TPG CAM Row";
        Flow: Record "TPG CAM Flow Row";
        Line: Record "TPG CAM Flow Line";
        Log: Codeunit "SH Trace";
    begin
        Row.DeleteAll();
        Flow.DeleteAll();
        Line.DeleteAll();
        Insert('A', 'a');
        Insert('B', 'b');
        Insert('C', 'c');
        Commit();
        Log.Reset();
    end;

    local procedure Insert(No: Code[10]; Name: Text[30])
    var
        Row: Record "TPG CAM Row";
        Flow: Record "TPG CAM Flow Row";
    begin
        Row."No." := No;
        Row.Name := Name;
        Row.Insert();
        Flow."No." := No;
        Flow.Name := Name;
        Flow.Insert();
    end;

    local procedure AddShownLine()
    var
        Line: Record "TPG CAM Flow Line";
    begin
        Line."Parent No." := 'A';
        Line."Line No." := 1;
        Line.Insert();
        Commit();
    end;

    local procedure KeepOneRow()
    var
        Row: Record "TPG CAM Row";
    begin
        Row.SetFilter("No.", '<>A');
        Row.DeleteAll();
        Commit();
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

    local procedure StoredFlow() Result: Text
    var
        Flow: Record "TPG CAM Flow Row";
    begin
        if Flow.FindSet() then
            repeat
                Flow.CalcFields(Lines);
                Result += Flow."No." + '.' + Format(Flow.Lines) + ' ';
            until Flow.Next() = 0;
    end;

    [Test]
    procedure Page_CloseInAction_MoreAgr_AfterLast_LaterRecKept()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that calls FindLast after CurrPage.Close() keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterLastClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(C.c x=A.a f= k=No. Yes);R(C.c);');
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
    procedure Page_CloseInAction_MoreAgr_MovedAfterLast_LaterRecKept()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that moves, closes and then calls FindLast keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.MovedAfterLastClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);F(C.c x=A.a f= k=No. Yes);R(C.c);');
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
    procedure Page_CloseInAction_MoreAgr_AfterNext_LaterRecKept()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that calls Next after CurrPage.Close() keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterNextClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(B.b x=A.a f= k=No. Yes);R(B.b);');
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
    procedure Page_CloseInAction_MoreAgr_AfterGet_LaterRecKept()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that gets another row after CurrPage.Close() keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterGetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(C.c x=A.a f= k=No. Yes);R(C.c);');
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
    procedure Page_CloseInAction_MoreAgr_AfterModify_LaterRecKept()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that moves, closes and then modifies Rec keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterModifyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);F(A.after x=A.a f= k=No. Yes);R(A.after);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.after B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreAgr_AfterDelete_LaterRecKept()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that moves, closes and then deletes Rec keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterDeleteClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);F(A.a x=A.a f= k=No. Yes);R(B.b);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreAgr_AfterFilter_LaterRecKept()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that moves, closes and then filters Rec keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterFilterClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);F(B.b x=A.a f=No.: <>A k=No. Yes);R(B.b);');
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
    procedure Page_CloseInAction_MoreAgr_AfterError_ErrorRaised()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that moves, closes and then raises an error ends with the error raised and the page closed
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        asserterror List.AfterErrorClose.Invoke();
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke|text', 'after close');
        Observer.Expect('invoke|code', 'TestWrapped:Dialog');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);');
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
    procedure Page_CloseInAction_MoreBothCl_AfterLast_LaterRecKept()
    // CLAIM: on a read-only List with both read triggers and close triggers, opened with OpenView, an action that calls FindLast after CurrPage.Close() keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterLastClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);F(C.c x=A.a f= k=No. Yes);R(C.c);');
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
    procedure Page_CloseInAction_MoreBothCl_MovedAfterLast_LaterRecKept()
    // CLAIM: on a read-only List with both read triggers and close triggers, opened with OpenView, an action that moves, closes and then calls FindLast keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.MovedAfterLastClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);F(C.c x=A.a f= k=No. Yes);R(C.c);');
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
    procedure Page_CloseInAction_MoreBothCl_AfterNext_LaterRecKept()
    // CLAIM: on a read-only List with both read triggers and close triggers, opened with OpenView, an action that calls Next after CurrPage.Close() keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterNextClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);F(B.b x=A.a f= k=No. Yes);R(B.b);');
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
    procedure Page_CloseInAction_MoreBothCl_AfterGet_LaterRecKept()
    // CLAIM: on a read-only List with both read triggers and close triggers, opened with OpenView, an action that gets another row after CurrPage.Close() keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterGetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);F(C.c x=A.a f= k=No. Yes);R(C.c);');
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
    procedure Page_CloseInAction_MoreBothCl_AfterModify_LaterRecKept()
    // CLAIM: on a read-only List with both read triggers and close triggers, opened with OpenView, an action that moves, closes and then modifies Rec keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterModifyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);F(A.after x=A.a f= k=No. Yes);R(A.after);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.after B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreBothCl_AfterDelete_LaterRecKept()
    // CLAIM: on a read-only List with both read triggers and close triggers, opened with OpenView, an action that moves, closes and then deletes Rec keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterDeleteClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);F(A.a x=A.a f= k=No. Yes);R(B.b);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreBothCl_AfterFilter_LaterRecKept()
    // CLAIM: on a read-only List with both read triggers and close triggers, opened with OpenView, an action that moves, closes and then filters Rec keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterFilterClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);F(B.b x=A.a f=No.: <>A k=No. Yes);R(B.b);');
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
    procedure Page_CloseInAction_MoreBothCl_AfterError_ErrorRaised()
    // CLAIM: on a read-only List with both read triggers and close triggers, opened with OpenView, an action that moves, closes and then raises an error ends with the error raised and the page closed
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        asserterror List.AfterErrorClose.Invoke();
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('invoke|text', 'after close');
        Observer.Expect('invoke|code', 'TestWrapped:Dialog');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);');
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
    procedure Page_CloseInAction_MoreNoRead_AfterLast_LaterRecKept()
    // CLAIM: on a read-only List without triggers, opened with OpenView, an action that calls FindLast after CurrPage.Close() keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterLastClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);F(C.c x=A.a f= k=No. Yes);');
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
    procedure Page_CloseInAction_MoreNoRead_MovedAfterLast_LaterRecKept()
    // CLAIM: on a read-only List without triggers, opened with OpenView, an action that moves, closes and then calls FindLast keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.MovedAfterLastClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);F(C.c x=A.a f= k=No. Yes);');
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
    procedure Page_CloseInAction_MoreNoRead_AfterNext_LaterRecKept()
    // CLAIM: on a read-only List without triggers, opened with OpenView, an action that calls Next after CurrPage.Close() keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterNextClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);F(B.b x=A.a f= k=No. Yes);');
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
    procedure Page_CloseInAction_MoreNoRead_AfterGet_LaterRecKept()
    // CLAIM: on a read-only List without triggers, opened with OpenView, an action that gets another row after CurrPage.Close() keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterGetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);F(C.c x=A.a f= k=No. Yes);');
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
    procedure Page_CloseInAction_MoreNoRead_AfterModify_LaterRecKept()
    // CLAIM: on a read-only List without triggers, opened with OpenView, an action that moves, closes and then modifies Rec keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterModifyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);F(A.after x=A.a f= k=No. Yes);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.after B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreNoRead_AfterDelete_LaterRecKept()
    // CLAIM: on a read-only List without triggers, opened with OpenView, an action that moves, closes and then deletes Rec keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterDeleteClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);F(A.a x=A.a f= k=No. Yes);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreNoRead_AfterFilter_LaterRecKept()
    // CLAIM: on a read-only List without triggers, opened with OpenView, an action that moves, closes and then filters Rec keeps what it did to Rec after the call, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterFilterClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);F(B.b x=A.a f=No.: <>A k=No. Yes);');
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
    procedure Page_CloseInAction_MoreNoRead_AfterError_ErrorRaised()
    // CLAIM: on a read-only List without triggers, opened with OpenView, an action that moves, closes and then raises an error ends with the error raised and the page closed
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        asserterror List.AfterErrorClose.Invoke();
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('invoke|text', 'after close');
        Observer.Expect('invoke|code', 'TestWrapped:Dialog');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);');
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
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_MoreErr_Walk_PageStaysOpen()
    // CLAIM: on a List whose OnQueryClosePage raises an error, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreErr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeMoreErrWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownMoreErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_MoreErr_SameChanged_PageStaysOpen()
    // CLAIM: on a List whose OnQueryClosePage raises an error, opened with OpenView, an action that changes the shown row unsaved and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreErr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeMoreErrSameChanged(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownMoreErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_MoreErr_CloseOnly_PageStaysOpen()
    // CLAIM: on a List whose OnQueryClosePage raises an error, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreErr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeMoreErrCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownMoreErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_MoreErrNoRead_Walk_PageStaysOpen()
    // CLAIM: on a List without read triggers whose OnQueryClosePage raises an error, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreErrNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeMoreErrNoReadWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownMoreErrNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreErrNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_MoreErrNoRead_SameChanged_PageStaysOpen()
    // CLAIM: on a List without read triggers whose OnQueryClosePage raises an error, opened with OpenView, an action that changes the shown row unsaved and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreErrNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeMoreErrNoReadSameChanged(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownMoreErrNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreErrNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_MoreErrNoRead_CloseOnly_PageStaysOpen()
    // CLAIM: on a List without read triggers whose OnQueryClosePage raises an error, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreErrNoRead";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeMoreErrNoReadCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownMoreErrNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreErrNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreAgr_Walk_Sorted_ShownRowBack()
    // CLAIM: on a read-only List with OnAfterGetRecord, whose sort key the test set descending, an action that walks Rec to the last row and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        List.Filter.SetCurrentKey(Name);
        List.Filter.Ascending(false);
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('action', 'R(C.c);R(C.c);R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreAgr_Get_Sorted_ShownRowBack()
    // CLAIM: on a read-only List with OnAfterGetRecord, whose sort key the test set descending, an action that gets row C, the row the descending order already shows, and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        List.Filter.SetCurrentKey(Name);
        List.Filter.Ascending(false);
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreAgr_CloseOnly_Sorted_ShownRowBack()
    // CLAIM: on a read-only List with OnAfterGetRecord, whose sort key the test set descending, an action that only calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        List.Filter.SetCurrentKey(Name);
        List.Filter.Ascending(false);
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(C.c);R(B.b);R(A.a);');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreAgr_Walk_Trap_ShownRowBack()
    // CLAIM: on a read-only List with OnAfterGetRecord, run with Page.Run and trapped, an action that walks Rec to the last row and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.Trap();
        Page.Run(Page::"TPG CAM MoreAgr");
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);R(A.a);');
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
    [HandlerFunctions('CamMoreAgrWalkHandler')]
    procedure Page_CloseInAction_MoreAgr_Walk_Handler_ShownRowBack()
    // CLAIM: on a read-only List with OnAfterGetRecord, run with Page.Run into a PageHandler, an action that walks Rec to the last row and calls CurrPage.Close() sees the shown row in Rec
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.Run(Page::"TPG CAM MoreAgr");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreAgr_SameChanged_Trap_ShownRowBack()
    // CLAIM: on a read-only List with OnAfterGetRecord, run with Page.Run and trapped, an action that changes the shown row unsaved and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.Trap();
        Page.Run(Page::"TPG CAM MoreAgr");
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);R(A.a);');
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
    [HandlerFunctions('CamMoreAgrSameChangedHandler')]
    procedure Page_CloseInAction_MoreAgr_SameChanged_Handler_ShownRowBack()
    // CLAIM: on a read-only List with OnAfterGetRecord, run with Page.Run into a PageHandler, an action that changes the shown row unsaved and calls CurrPage.Close() sees the shown row in Rec
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.Run(Page::"TPG CAM MoreAgr");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);E(A.a x=A.a f= k=No. Yes);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreNoRead_Walk_Sorted_ShownRowBack()
    // CLAIM: on a read-only List without triggers, whose sort key the test set descending, an action that walks Rec to the last row and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        List.Filter.SetCurrentKey(Name);
        List.Filter.Ascending(false);
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(C.c x=C.c f= k=Name No);');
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
    procedure Page_CloseInAction_MoreNoRead_Get_Sorted_ShownRowBack()
    // CLAIM: on a read-only List without triggers, whose sort key the test set descending, an action that gets row C, the row the descending order already shows, and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        List.Filter.SetCurrentKey(Name);
        List.Filter.Ascending(false);
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(C.c x=C.c f= k=Name No);');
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
    procedure Page_CloseInAction_MoreNoRead_CloseOnly_Sorted_ShownRowBack()
    // CLAIM: on a read-only List without triggers, whose sort key the test set descending, an action that only calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.OpenView();
        List.Filter.SetCurrentKey(Name);
        List.Filter.Ascending(false);
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(C.c x=C.c f= k=Name No);');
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
    procedure Page_CloseInAction_MoreNoRead_Walk_Trap_ShownRowBack()
    // CLAIM: on a read-only List without triggers, run with Page.Run and trapped, an action that walks Rec to the last row and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.Trap();
        Page.Run(Page::"TPG CAM MoreNoRead");
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);');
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
    [HandlerFunctions('CamMoreNoReadWalkHandler')]
    procedure Page_CloseInAction_MoreNoRead_Walk_Handler_ShownRowBack()
    // CLAIM: on a read-only List without triggers, run with Page.Run into a PageHandler, an action that walks Rec to the last row and calls CurrPage.Close() sees the shown row in Rec
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.Run(Page::"TPG CAM MoreNoRead");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'H.in;E(A.a x=A.a f= k=No. Yes);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreNoRead_SameChanged_Trap_ShownRowBack()
    // CLAIM: on a read-only List without triggers, run with Page.Run and trapped, an action that changes the shown row unsaved and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreNoRead";
    begin
        Initialize();
        List.Trap();
        Page.Run(Page::"TPG CAM MoreNoRead");
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreNoRead(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreNoRead(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', '');
        Observer.Expect('action', 'E(A.a x=A.a f= k=No. Yes);');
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
    [HandlerFunctions('CamMoreNoReadSameChangedHandler')]
    procedure Page_CloseInAction_MoreNoRead_SameChanged_Handler_ShownRowBack()
    // CLAIM: on a read-only List without triggers, run with Page.Run into a PageHandler, an action that changes the shown row unsaved and calls CurrPage.Close() sees the shown row in Rec
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.Run(Page::"TPG CAM MoreNoRead");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'H.in;E(A.a x=A.a f= k=No. Yes);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreBothCl_Walk_Trap_ShownRowBack()
    // CLAIM: on a read-only List with both read triggers and close triggers, run with Page.Run and trapped, an action that walks Rec to the last row and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.Trap();
        Page.Run(Page::"TPG CAM MoreBothCl");
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);R(A.a);');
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
    [HandlerFunctions('CamMoreBothClWalkHandler')]
    procedure Page_CloseInAction_MoreBothCl_Walk_Handler_ShownRowBack()
    // CLAIM: on a read-only List with both read triggers and close triggers, run with Page.Run into a PageHandler, an action that walks Rec to the last row and calls CurrPage.Close() sees the shown row in Rec
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.Run(Page::"TPG CAM MoreBothCl");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);H.in;R(A.a);R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreBothCl_SameChanged_Trap_ShownRowBack()
    // CLAIM: on a read-only List with both read triggers and close triggers, run with Page.Run and trapped, an action that changes the shown row unsaved and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreBothCl";
    begin
        Initialize();
        List.Trap();
        Page.Run(Page::"TPG CAM MoreBothCl");
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreBothCl(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreBothCl(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);R(A.a);');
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
    [HandlerFunctions('CamMoreBothClSameChangedHandler')]
    procedure Page_CloseInAction_MoreBothCl_SameChanged_Handler_ShownRowBack()
    // CLAIM: on a read-only List with both read triggers and close triggers, run with Page.Run into a PageHandler, an action that changes the shown row unsaved and calls CurrPage.Close() sees the shown row in Rec
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.Run(Page::"TPG CAM MoreBothCl");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);H.in;R(A.a);Q(A.a x=A.a a=OK);X(A.a x=A.a);E(A.a x=A.a f= k=No. Yes);R(A.a);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreView_Walk_ShownRowBack()
    // CLAIM: on a List with a descending SourceTableView, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreView";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.WalkClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreView(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreView(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreView_Get_ShownRowBack()
    // CLAIM: on a List with a descending SourceTableView, opened with OpenView, an action that gets row C, the row the descending order already shows, and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreView";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.GetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreView(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreView(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreView_SameChanged_ShownRowBack()
    // CLAIM: on a List with a descending SourceTableView, opened with OpenView, an action that changes the shown row unsaved and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreView";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.SameChangedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreView(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreView(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreView_CloseOnly_ShownRowBack()
    // CLAIM: on a List with a descending SourceTableView, opened with OpenView, an action that only calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreView";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.CloseOnlyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreView(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreView(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreView_Filter_ShownRowBack()
    // CLAIM: on a List with a descending SourceTableView, opened with OpenView, an action that filters Rec to a row that is the shown one and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreView";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.FilterClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreView(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreView(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreView_Reset_ShownRowBack()
    // CLAIM: on a List with a descending SourceTableView, opened with OpenView, an action that resets Rec, gets the shown row and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreView";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ResetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreView(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreView(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreView_Key_ShownRowBack()
    // CLAIM: on a List with a descending SourceTableView, opened with OpenView, an action that sets another sort key, gets the shown row and calls CurrPage.Close() sees the shown row, sort and filters in Rec, and the page closes
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreView";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.KeyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreView(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreView(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(C.c);R(B.b);R(A.a);R(C.c);');
        Observer.Expect('action', 'R(C.c);E(C.c x=C.c f= k=Name No);R(C.c);');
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
    procedure Page_CloseInAction_MoreFlow_Insert_ShownRowBack()
    // CLAIM: on a List showing a FlowField, opened with OpenView, an action that adds a line to the shown row and calls CurrPage.Close() sees the FlowField value the list showed, and the row read after it has the new count
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreFlow";
    begin
        Initialize();
        AddShownLine();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.InsertClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreFlow(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreFlow(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', StoredFlow());
        Observer.Expect('open', 'R(A.a n=1);R(B.b n=0);R(C.c n=0);R(A.a n=1);');
        Observer.Expect('action', 'R(A.a n=1);E(A.a n=1 xn=1);R(A.a n=2);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.2 B.0 C.0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreFlow_InsertGet_ShownRowBack()
    // CLAIM: on a List showing a FlowField, opened with OpenView, an action that adds a line, gets another row and calls CurrPage.Close() sees the FlowField value the list showed, and the row read after it has the new count
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreFlow";
    begin
        Initialize();
        AddShownLine();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.InsertGetClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreFlow(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreFlow(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', StoredFlow());
        Observer.Expect('open', 'R(A.a n=1);R(B.b n=0);R(C.c n=0);R(A.a n=1);');
        Observer.Expect('action', 'R(A.a n=1);R(A.a n=2);E(A.a n=1 xn=1);R(A.a n=2);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.2 B.0 C.0 ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreFlow_InsertCalc_ShownRowBack()
    // CLAIM: on a List showing a FlowField, opened with OpenView, an action that adds a line, calls CalcFields and CurrPage.Close() sees the FlowField value the list showed, and the row read after it has the new count
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreFlow";
    begin
        Initialize();
        AddShownLine();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.InsertCalcClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreFlow(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreFlow(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', StoredFlow());
        Observer.Expect('open', 'R(A.a n=1);R(B.b n=0);R(C.c n=0);R(A.a n=1);');
        Observer.Expect('action', 'R(A.a n=1);E(A.a n=1 xn=1);R(A.a n=2);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.2 B.0 C.0 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_EdErr_Walk_Edit_PageStaysOpen()
    // CLAIM: on an editable List whose OnQueryClosePage raises an error, opened with OpenEdit, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM EdErr";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeEdErrWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownEdErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_EdErr_Walk_Switch_PageStaysOpen()
    // CLAIM: on an editable List whose OnQueryClosePage raises an error, opened with OpenEdit and switched with the View action, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM EdErr";
    begin
        Initialize();
        List.OpenEdit();
        List.View.Invoke();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeEdErrWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownEdErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler,CamEdErrWalkModalHandler')]
    procedure Page_CloseInAction_EdErr_Walk_Modal_PageStaysOpen()
    // CLAIM: on an editable List whose OnQueryClosePage raises an error, run with Page.RunModal into a ModalPageHandler, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.RunModal(Page::"TPG CAM EdErr");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);H.out;H.shown A.a;Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_WsErr_Walk_Edit_PageStaysOpen()
    // CLAIM: on a Worksheet whose OnQueryClosePage raises an error, opened with OpenEdit, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM WsErr";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeWsErrWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownWsErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseWsErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_TmpErr_Walk_PageStaysOpen()
    // CLAIM: on a List on a temporary source whose OnQueryClosePage raises an error, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM TmpErr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeTmpErrWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownTmpErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTmpErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_CurrErr_Walk_PageStaysOpen()
    // CLAIM: on a List with both read triggers whose OnQueryClosePage raises an error, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM CurrErr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeCurrErrWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownCurrErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCurrErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_CloseErr_Walk_PageStaysOpen()
    // CLAIM: on a List with OnClosePage whose OnQueryClosePage raises an error, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM CloseErr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeCloseErrWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownCloseErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCloseErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_OnceTrue_Walk_ClosedBySecondQuery()
    // CLAIM: on a List whose OnQueryClosePage raises once and then returns true, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM OnceTrue";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeOnceTrueWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownOnceTrue(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseOnceTrue(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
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
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_OnceFalse_Walk_PageStaysOpen()
    // CLAIM: on a List whose OnQueryClosePage raises once and then returns false, opened with OpenView, an action that walks Rec to the last row and calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM OnceFalse";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeOnceFalseWalk(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownOnceFalse(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseOnceFalse(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);');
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
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_EdErr_CloseOnly_Edit_PageStaysOpen()
    // CLAIM: on an editable List whose OnQueryClosePage raises an error, opened with OpenEdit, an action that only calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM EdErr";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeEdErrCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownEdErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_EdErr_CloseOnly_Switch_PageStaysOpen()
    // CLAIM: on an editable List whose OnQueryClosePage raises an error, opened with OpenEdit and switched with the View action, an action that only calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM EdErr";
    begin
        Initialize();
        List.OpenEdit();
        List.View.Invoke();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeEdErrCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownEdErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler,CamEdErrCloseOnlyModalHandler')]
    procedure Page_CloseInAction_EdErr_CloseOnly_Modal_PageStaysOpen()
    // CLAIM: on an editable List whose OnQueryClosePage raises an error, run with Page.RunModal into a ModalPageHandler, an action that only calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.RunModal(Page::"TPG CAM EdErr");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);H.out;H.shown A.a;Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_WsErr_CloseOnly_Edit_PageStaysOpen()
    // CLAIM: on a Worksheet whose OnQueryClosePage raises an error, opened with OpenEdit, an action that only calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM WsErr";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeWsErrCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownWsErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseWsErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_TmpErr_CloseOnly_PageStaysOpen()
    // CLAIM: on a List on a temporary source whose OnQueryClosePage raises an error, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM TmpErr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeTmpErrCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownTmpErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTmpErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_CurrErr_CloseOnly_PageStaysOpen()
    // CLAIM: on a List with both read triggers whose OnQueryClosePage raises an error, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM CurrErr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeCurrErrCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownCurrErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCurrErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);C(A.a x=.);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_CloseErr_CloseOnly_PageStaysOpen()
    // CLAIM: on a List with OnClosePage whose OnQueryClosePage raises an error, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open with the shown row, OnQueryClosePage asked again after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM CloseErr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeCloseErrCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Log.SetAnswer('Close', true);
        Observer.Observe('shown-ok', Format(TryShownCloseErr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseCloseErr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('invoke-ok', 'Yes');
        Observer.Expect('invoke|text', '');
        Observer.Expect('invoke|code', 'PageCloseRequest');
        Observer.Expect('action', 'R(A.a);Q(A.a x=A.a a=OK);M(query close);E(A.a x=A.a f= k=No. Yes);R(A.a);Q(A.a x=A.a a=OK);M(query close);');
        Observer.Expect('shown', 'A.a');
        Observer.Expect('shown-ok', 'Yes');
        Observer.Expect('shown-error|text', '');
        Observer.Expect('shown-error|code', '');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('close-log', 'Q(A.a x=A.a a=OK);X(A.a x=A.a);');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_OnceTrue_CloseOnly_ClosedBySecondQuery()
    // CLAIM: on a List whose OnQueryClosePage raises once and then returns true, opened with OpenView, an action that only calls CurrPage.Close() closes the page when the second OnQueryClosePage returns true
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM OnceTrue";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeOnceTrueCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownOnceTrue(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseOnceTrue(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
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
    [HandlerFunctions('CamMoreMessageHandler')]
    procedure Page_CloseInAction_OnceFalse_CloseOnly_PageStaysOpen()
    // CLAIM: on a List whose OnQueryClosePage raises once and then returns false, opened with OpenView, an action that only calls CurrPage.Close() leaves the page open when the second OnQueryClosePage returns false
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM OnceFalse";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('invoke-ok', Format(TryInvokeOnceFalseCloseOnly(List)));
        Observer.ObserveError('invoke');
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownOnceFalse(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseOnceFalse(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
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
    procedure Page_CloseInAction_EdAfter_AfterDelete_Edit_NextRowRead()
    // CLAIM: on an editable List, opened with OpenEdit, an action that moves, closes and then deletes Rec reads the next row, B, after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM EdAfter";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.AfterDeleteClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownEdAfter(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdAfter(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);F(A.a x=A.a f= k=No. Yes);R(B.b);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_WsAfter_AfterDelete_Edit_NextRowRead()
    // CLAIM: on a Worksheet, opened with OpenEdit, an action that moves, closes and then deletes Rec reads the next row, B, after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM WsAfter";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.AfterDeleteClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownWsAfter(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseWsAfter(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);F(A.a x=A.a f= k=No. Yes);R(B.b);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_TmpAfter_AfterDelete_NoRowRead()
    // CLAIM: on a List on a temporary source, opened with OpenView, an action that moves, closes and then deletes Rec reads no other row after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM TmpAfter";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.AfterDeleteClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownTmpAfter(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTmpAfter(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);F(A.a x=A.a f= k=No. Yes);');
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
    [HandlerFunctions('CamMoreAgrAfterDeleteModalHandler')]
    procedure Page_CloseInAction_MoreAgr_AfterDelete_Modal_NextRowRead()
    // CLAIM: on a read-only List with OnAfterGetRecord, run with Page.RunModal into a ModalPageHandler, an action that moves, closes and then deletes Rec reads the next row, B, after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.RunModal(Page::"TPG CAM MoreAgr");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);R(A.a);E(A.a x=A.a f= k=No. Yes);F(A.a x=A.a f= k=No. Yes);R(B.b);H.out;');
        Observer.Expect('stored', 'B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_EdAfter_Cleared_Edit_NoRowRead()
    // CLAIM: on an editable List, opened with OpenEdit, an action that calls Clear(Rec) after CurrPage.Close() reads no row after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM EdAfter";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.ClearedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownEdAfter(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdAfter(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(. x=A.a f= k=No. Yes);');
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
    procedure Page_CloseInAction_WsAfter_Cleared_Edit_NoRowRead()
    // CLAIM: on a Worksheet, opened with OpenEdit, an action that calls Clear(Rec) after CurrPage.Close() reads no row after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM WsAfter";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.ClearedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownWsAfter(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseWsAfter(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(. x=A.a f= k=No. Yes);');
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
    procedure Page_CloseInAction_TmpAfter_Cleared_NoRowRead()
    // CLAIM: on a List on a temporary source, opened with OpenView, an action that calls Clear(Rec) after CurrPage.Close() reads no row after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM TmpAfter";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ClearedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownTmpAfter(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTmpAfter(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(. x=A.a f= k=No. Yes);');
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
    [HandlerFunctions('CamMoreAgrClearedModalHandler')]
    procedure Page_CloseInAction_MoreAgr_Cleared_Modal_NoRowRead()
    // CLAIM: on a read-only List with OnAfterGetRecord, run with Page.RunModal into a ModalPageHandler, an action that calls Clear(Rec) after CurrPage.Close() reads no row after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.RunModal(Page::"TPG CAM MoreAgr");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);E(A.a x=A.a f= k=No. Yes);F(. x=A.a f= k=No. Yes);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_EdAfter_NewKey_Edit_LastRowRead()
    // CLAIM: on an editable List, opened with OpenEdit, an action that sets another key in Rec after CurrPage.Close() reads the last row, C, after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM EdAfter";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.NewKeyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownEdAfter(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseEdAfter(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(Z.a x=A.a f= k=No. Yes);R(C.c);');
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
    procedure Page_CloseInAction_WsAfter_NewKey_Edit_LastRowRead()
    // CLAIM: on a Worksheet, opened with OpenEdit, an action that sets another key in Rec after CurrPage.Close() reads the last row, C, after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM WsAfter";
    begin
        Initialize();
        List.OpenEdit();
        Observer.Observe('open', Log.Take());
        List.NewKeyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownWsAfter(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseWsAfter(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(Z.a x=A.a f= k=No. Yes);R(C.c);');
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
    procedure Page_CloseInAction_TmpAfter_NewKey_NoRowRead()
    // CLAIM: on a List on a temporary source, opened with OpenView, an action that sets another key in Rec after CurrPage.Close() reads no other row after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM TmpAfter";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.NewKeyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownTmpAfter(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseTmpAfter(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(Z.a x=A.a f= k=No. Yes);');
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
    [HandlerFunctions('CamMoreAgrNewKeyModalHandler')]
    procedure Page_CloseInAction_MoreAgr_NewKey_Modal_LastRowRead()
    // CLAIM: on a read-only List with OnAfterGetRecord, run with Page.RunModal into a ModalPageHandler, an action that sets another key in Rec after CurrPage.Close() reads the last row, C, after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
    begin
        Initialize();
        Page.RunModal(Page::"TPG CAM MoreAgr");
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('log', 'R(A.a);R(B.b);R(C.c);R(A.a);H.in;R(A.a);E(A.a x=A.a f= k=No. Yes);F(Z.a x=A.a f= k=No. Yes);R(C.c);H.out;');
        Observer.Expect('stored', 'A.a B.b C.c ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreAgr_Cleared_NoRowRead()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that calls Clear(Rec) after CurrPage.Close() reads no row after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.ClearedClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(. x=A.a f= k=No. Yes);');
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
    procedure Page_CloseInAction_MoreAgr_NewKey_LastRowRead()
    // CLAIM: on a read-only List with OnAfterGetRecord, opened with OpenView, an action that sets another key in Rec after CurrPage.Close() reads the last row, C, after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.NewKeyClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(Z.a x=A.a f= k=No. Yes);R(C.c);');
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
    procedure Page_CloseInAction_MoreAgr_DeleteShown_Last_PreviousRowRead()
    // CLAIM: on a read-only List with OnAfterGetRecord, with the last row shown, an action that deletes Rec after CurrPage.Close() reads the previous row, B, after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        List.OpenView();
        List.Last();
        Observer.Observe('open', Log.Take());
        List.DeleteShownClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);R(B.b);R(C.c);R(A.a);');
        Observer.Expect('action', 'R(C.c);R(C.c);E(C.c x=C.c f= k=No. Yes);F(C.c x=C.c f= k=No. Yes);R(B.b);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', 'A.a B.b ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_CloseInAction_MoreAgr_DeleteShown_Only_NoRowRead()
    // CLAIM: on a read-only List with OnAfterGetRecord, with one row in the table, an action that deletes Rec after CurrPage.Close() reads no row after the action
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        List: TestPage "TPG CAM MoreAgr";
    begin
        Initialize();
        KeepOneRow();
        List.OpenView();
        Observer.Observe('open', Log.Take());
        List.DeleteShownClose.Invoke();
        Observer.Observe('action', Log.Take());
        Observer.Observe('shown-ok', Format(TryShownMoreAgr(List, Observer)));
        Observer.ObserveError('shown-error');
        Observer.Observe('shown-log', Log.Take());
        Observer.Observe('close-ok', Format(TryCloseMoreAgr(List)));
        Observer.ObserveError('close');
        Observer.Observe('close-log', Log.Take());
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'R(A.a);');
        Observer.Expect('action', 'R(A.a);E(A.a x=A.a f= k=No. Yes);F(A.a x=A.a f= k=No. Yes);');
        Observer.Expect('shown-ok', 'No');
        Observer.Expect('shown-error|text', 'The TestPage is not open.');
        Observer.Expect('shown-error|code', 'TestPageNotOpened');
        Observer.Expect('shown-log', '');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('close-log', '');
        Observer.Expect('stored', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryShownMoreAgr(var List: TestPage "TPG CAM MoreAgr"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseMoreAgr(var List: TestPage "TPG CAM MoreAgr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownMoreBothCl(var List: TestPage "TPG CAM MoreBothCl"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseMoreBothCl(var List: TestPage "TPG CAM MoreBothCl")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownMoreNoRead(var List: TestPage "TPG CAM MoreNoRead"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseMoreNoRead(var List: TestPage "TPG CAM MoreNoRead")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownMoreErr(var List: TestPage "TPG CAM MoreErr"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseMoreErr(var List: TestPage "TPG CAM MoreErr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownMoreErrNoRead(var List: TestPage "TPG CAM MoreErrNoRead"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseMoreErrNoRead(var List: TestPage "TPG CAM MoreErrNoRead")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownMoreView(var List: TestPage "TPG CAM MoreView"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseMoreView(var List: TestPage "TPG CAM MoreView")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownMoreFlow(var List: TestPage "TPG CAM MoreFlow"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value() + '.' + List.LinesF.Value());
    end;

    [TryFunction]
    local procedure TryCloseMoreFlow(var List: TestPage "TPG CAM MoreFlow")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownEdErr(var List: TestPage "TPG CAM EdErr"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseEdErr(var List: TestPage "TPG CAM EdErr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownWsErr(var List: TestPage "TPG CAM WsErr"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseWsErr(var List: TestPage "TPG CAM WsErr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownTmpErr(var List: TestPage "TPG CAM TmpErr"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseTmpErr(var List: TestPage "TPG CAM TmpErr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownCurrErr(var List: TestPage "TPG CAM CurrErr"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseCurrErr(var List: TestPage "TPG CAM CurrErr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownCloseErr(var List: TestPage "TPG CAM CloseErr"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseCloseErr(var List: TestPage "TPG CAM CloseErr")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownOnceTrue(var List: TestPage "TPG CAM OnceTrue"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseOnceTrue(var List: TestPage "TPG CAM OnceTrue")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownOnceFalse(var List: TestPage "TPG CAM OnceFalse"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseOnceFalse(var List: TestPage "TPG CAM OnceFalse")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownEdAfter(var List: TestPage "TPG CAM EdAfter"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseEdAfter(var List: TestPage "TPG CAM EdAfter")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownWsAfter(var List: TestPage "TPG CAM WsAfter"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseWsAfter(var List: TestPage "TPG CAM WsAfter")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryShownTmpAfter(var List: TestPage "TPG CAM TmpAfter"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('shown', List.NoF.Value() + '.' + List.NameF.Value());
    end;

    [TryFunction]
    local procedure TryCloseTmpAfter(var List: TestPage "TPG CAM TmpAfter")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryInvokeMoreErrWalk(var List: TestPage "TPG CAM MoreErr")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeMoreErrSameChanged(var List: TestPage "TPG CAM MoreErr")
    begin
        List.SameChangedClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeMoreErrCloseOnly(var List: TestPage "TPG CAM MoreErr")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeMoreErrNoReadWalk(var List: TestPage "TPG CAM MoreErrNoRead")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeMoreErrNoReadSameChanged(var List: TestPage "TPG CAM MoreErrNoRead")
    begin
        List.SameChangedClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeMoreErrNoReadCloseOnly(var List: TestPage "TPG CAM MoreErrNoRead")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeEdErrWalk(var List: TestPage "TPG CAM EdErr")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeWsErrWalk(var List: TestPage "TPG CAM WsErr")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeTmpErrWalk(var List: TestPage "TPG CAM TmpErr")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCurrErrWalk(var List: TestPage "TPG CAM CurrErr")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCloseErrWalk(var List: TestPage "TPG CAM CloseErr")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOnceTrueWalk(var List: TestPage "TPG CAM OnceTrue")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOnceFalseWalk(var List: TestPage "TPG CAM OnceFalse")
    begin
        List.WalkClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeEdErrCloseOnly(var List: TestPage "TPG CAM EdErr")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeWsErrCloseOnly(var List: TestPage "TPG CAM WsErr")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeTmpErrCloseOnly(var List: TestPage "TPG CAM TmpErr")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCurrErrCloseOnly(var List: TestPage "TPG CAM CurrErr")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCloseErrCloseOnly(var List: TestPage "TPG CAM CloseErr")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOnceTrueCloseOnly(var List: TestPage "TPG CAM OnceTrue")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOnceFalseCloseOnly(var List: TestPage "TPG CAM OnceFalse")
    begin
        List.CloseOnlyClose.Invoke();
    end;

    [TryFunction]
    local procedure TryReadEdErr(var List: TestPage "TPG CAM EdErr"; var Shown: Text)
    begin
        Shown := List.NoF.Value() + '.' + List.NameF.Value();
    end;

    [PageHandler]
    procedure CamMoreAgrWalkHandler(var List: TestPage "TPG CAM MoreAgr")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.WalkClose.Invoke();
        Log.Add('H.out');
    end;

    [PageHandler]
    procedure CamMoreAgrSameChangedHandler(var List: TestPage "TPG CAM MoreAgr")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.SameChangedClose.Invoke();
        Log.Add('H.out');
    end;

    [PageHandler]
    procedure CamMoreNoReadWalkHandler(var List: TestPage "TPG CAM MoreNoRead")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.WalkClose.Invoke();
        Log.Add('H.out');
    end;

    [PageHandler]
    procedure CamMoreNoReadSameChangedHandler(var List: TestPage "TPG CAM MoreNoRead")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.SameChangedClose.Invoke();
        Log.Add('H.out');
    end;

    [PageHandler]
    procedure CamMoreBothClWalkHandler(var List: TestPage "TPG CAM MoreBothCl")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.WalkClose.Invoke();
        Log.Add('H.out');
    end;

    [PageHandler]
    procedure CamMoreBothClSameChangedHandler(var List: TestPage "TPG CAM MoreBothCl")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.SameChangedClose.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure CamEdErrWalkModalHandler(var List: TestPage "TPG CAM EdErr")
    var
        Log: Codeunit "SH Trace";
        Shown: Text;
    begin
        Log.Add('H.in');
        List.WalkClose.Invoke();
        Log.Add('H.out');
        if TryReadEdErr(List, Shown) then
            Log.Add('H.shown ' + Shown)
        else
            Log.Add('H.shown-error ' + GetLastErrorText());
        Log.SetAnswer('Close', true);
    end;

    [ModalPageHandler]
    procedure CamEdErrCloseOnlyModalHandler(var List: TestPage "TPG CAM EdErr")
    var
        Log: Codeunit "SH Trace";
        Shown: Text;
    begin
        Log.Add('H.in');
        List.CloseOnlyClose.Invoke();
        Log.Add('H.out');
        if TryReadEdErr(List, Shown) then
            Log.Add('H.shown ' + Shown)
        else
            Log.Add('H.shown-error ' + GetLastErrorText());
        Log.SetAnswer('Close', true);
    end;

    [ModalPageHandler]
    procedure CamMoreAgrAfterDeleteModalHandler(var List: TestPage "TPG CAM MoreAgr")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.AfterDeleteClose.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure CamMoreAgrClearedModalHandler(var List: TestPage "TPG CAM MoreAgr")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.ClearedClose.Invoke();
        Log.Add('H.out');
    end;

    [ModalPageHandler]
    procedure CamMoreAgrNewKeyModalHandler(var List: TestPage "TPG CAM MoreAgr")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.in');
        List.NewKeyClose.Invoke();
        Log.Add('H.out');
    end;

    [MessageHandler]
    procedure CamMoreMessageHandler(Message: Text[1024])
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('M(' + Message + ')');
    end;
}
