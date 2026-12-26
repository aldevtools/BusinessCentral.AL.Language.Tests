// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76090 "LT SVR Job" (file SetViewMalformedRecRef.al)
// Probe: Record.SetView on a temporary record with the malformed views of SetViewMalformed.al. The prior filter is Customer No.=C2.
// Facts (BC 27.5, 28.5 and 29.0 gave the same result in every cell; the record carried the filter Customer No.=C2 before each call; companion of SetViewMalformed.al, runner issue 9990):
//   The same cells give the same result on a Record, a temporary Record, a RecordRef and a temporary RecordRef, inside a TryFunction whose result is used, and inside the OnRun of a codeunit started by a guarded if Codeunit.Run.
//   Raises at the SetView call with "Invalid expression of type: table view." and the view text after a backslash (code DB:Ok); the record keeps its earlier view and filter: an empty WHERE() (also lower case, with SORTING, with a space); a condition without FILTER( or CONST( after the field, quoted or range value included (WHERE(Customer No.='C1'), WHERE(Customer No.=C1..C3), WHERE(Field2=C1), WHERE(Area=N)); WHERE(=CONST(C1)), WHERE(=FILTER()), =FILTER(X) and an empty field name; FILTERS() and WHERE(Customer No.=FILTERS()); NFILTER(...); a stray closing parenthesis after or before the view; an unclosed FILTER(; a misspelled keyword; plain text.
//   Does not raise, the condition is dropped: a field that is not in the table in FILTER( or CONST( (also Field99, lower case, with SORTING); a stray opening parenthesis before WHERE((; SORTING with no such key. A view that keeps no condition replaces the earlier filter (Count sees every row); the empty string clears the view.
//   Applies, no error: lower and mixed case keywords, a quoted value in FILTER('C1'), a range FILTER(C1..C3), Field2=FILTER(C1), FILTER() with nothing inside (written back as FILTER(==)) next to another valid condition, a caption in place of the field name (GetView writes the caption).
//   Views of three or more conditions: a condition with an unknown field is dropped and the others apply, in the first, middle or last place, also when two are dropped or all three; a duplicate comma is accepted; a condition without a keyword, an empty field name, a trailing comma, a missing comma, an unclosed or a stray parenthesis in one condition raise and none of the conditions applies; with the same field twice the later wins. A try-function whose SetView raises ends there (the statement after it does not run), the result is false and GetLastErrorText and code are those of the direct call.
//   In the OnRun of a codeunit with TableNo, a successful SetView changes the filters of the record passed by the caller; through RecordRef.GetTable(Rec) it does not.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what they produced. The corpus CI matrix confirms.
// BC versions: 27, 28 and 29

codeunit 76093 "LT SVR Temp Record"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(var Job: Record "LT SVR Job" temporary)
    begin
        Job.DeleteAll();
        Add(Job, 'A', 'C1', 1, 'N');
        Add(Job, 'B', 'C2', 2, 'S');
        Add(Job, 'C', 'C1', 0, 'N');
        Add(Job, 'D', 'C1', 4, 'S');
        Job.SetRange("Customer No.", 'C2');
    end;

    local procedure Add(var Job: Record "LT SVR Job" temporary; Code: Code[20]; CustomerNo: Code[20]; Amount: Integer; Region: Code[10])
    begin
        Job.Init();
        Job.Code := Code;
        Job."Customer No." := CustomerNo;
        Job.Amount := Amount;
        Job.Region := Region;
        Job.Insert();
    end;

    [TryFunction]
    local procedure TrySetView(var Job: Record "LT SVR Job" temporary; View: Text)
    begin
        Job.SetView(View);
    end;

    [TryFunction]
    local procedure TryView(var Job: Record "LT SVR Job" temporary; var Result: Text)
    begin
        Result := Job.GetView();
    end;

    [TryFunction]
    local procedure TryFilters(var Job: Record "LT SVR Job" temporary; var Result: Text)
    begin
        Result := Job.GetFilters();
    end;

    [TryFunction]
    local procedure TryCount(var Job: Record "LT SVR Job" temporary; var Result: Integer)
    begin
        Result := Job.Count();
    end;

    [TryFunction]
    local procedure TryFindFirst(var Job: Record "LT SVR Job" temporary; var Result: Text)
    begin
        if Job.FindFirst() then
            Result := Job.Code
        else
            Result := 'not found';
    end;

    // What the record holds after the SetView call: GetView, GetFilters, then the first reads (Count, FindFirst).
    local procedure ObserveAfter(var Job: Record "LT SVR Job" temporary; var Observer: Codeunit "Probe Observer")
    var
        Text: Text;
        Number: Integer;
    begin
        if TryView(Job, Text) then
            Observer.Observe('view', Text)
        else
            Observer.ObserveError('view_err');
        if TryFilters(Job, Text) then
            Observer.Observe('filters', Text)
        else
            Observer.ObserveError('filters_err');
        if TryCount(Job, Number) then
            Observer.Observe('count', Format(Number))
        else
            Observer.ObserveError('count_err');
        if TryFindFirst(Job, Text) then
            Observer.Observe('find_first', Text)
        else
            Observer.ObserveError('find_first_err');
    end;

    [Test]
    procedure SetView_EmptyWhere()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE()');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyWhereSorting()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('SORTING(Code) WHERE()');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Code) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyWhereSpace()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE( )');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE( )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NFilterDot()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(NFILTER(o.=X1))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NFILTER(o.=X1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NoKeyword()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(NoSuchField=X1)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuchField=X1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValidNoKeyword()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=C1)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuchField=FILTER(X))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownConst()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuchField=CONST(X))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownNumber()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Field99=FILTER(X))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownWithSorting()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('SORTING(Code) WHERE(NoSuchField=FILTER(X))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyFieldName()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(=FILTER(X))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER(X))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_BareEqFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('=FILTER(X)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\=FILTER(X)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_StrayCloseAfter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=FILTER(C1)))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=FILTER(C1)))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_StrayCloseAfterSpace()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=FILTER(C1)) )');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=FILTER(C1)) )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_StrayOpenBefore()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE((Customer No.=FILTER(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_StrayCloseBefore()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView(')WHERE(Customer No.=FILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\)WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnclosedFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=FILTER(C1)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=FILTER(C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NestedParens()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER((C1)))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CaptionFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Area=FILTER(N))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))');
        Observer.Expect('filters', 'Area: N');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NameFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Region=FILTER(N))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))');
        Observer.Expect('filters', 'Area: N');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CaptionNoKeyword()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Area=N)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Area=N)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CaptionUnclosed()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Area=FILTER(N)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Area=FILTER(N)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NFilterValid()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=NFILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=NFILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SortingUnknownKey()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('SORTING(NoSuchField)');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Misspelled()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERES(Customer No.=FILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERES(Customer No.=FILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Garbage()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('garbage');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\garbage');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyString()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValidFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValidConst()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=CONST(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValueQuotedFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER(''C1''))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValueQuotedBare()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=''C1'')');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=''C1'')');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValueRangeFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER(C1..C3))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1..C3))');
        Observer.Expect('filters', 'Customer No.: C1..C3');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValueRangeBare()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=C1..C3)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=C1..C3)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FieldNumberBare()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Field2=C1)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Field2=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FieldNumberFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Field2=FILTER(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EqConstNoField()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(=CONST(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=CONST(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EqFilterEmptyNoField()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(=FILTER())');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FiltersEmpty()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=FILTERS())');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=FILTERS())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FiltersEmptyBare()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('FILTERS()');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\FILTERS()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownThenValid()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Field99=FILTER(X),Customer No.=FILTER(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValidThenUnknown()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER(C1),Field99=FILTER(X))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownEmptyThenValid()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Field99=FILTER(),Customer No.=FILTER(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValidThenEmptyFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER(C1),Amount=FILTER())');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1),Amount=FILTER(==))');
        Observer.Expect('filters', 'Customer No.: C1, Amount: ==');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyFilterThenValid()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Amount=FILTER(),Customer No.=FILTER(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1),Amount=FILTER(==))');
        Observer.Expect('filters', 'Customer No.: C1, Amount: ==');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_LowerWhereFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('where(Customer No.=filter(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_LowerWhereConst()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('where(Customer No.=const(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_LowerSortingWhere()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('sorting(Code) where(Customer No.=filter(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_LowerSortingOnly()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('sorting(Code)');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_LowerEmptyWhere()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('where()');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\where()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_LowerUnknownFilter()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('where(NoSuchField=filter(X))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_MixedCaseKeywords()
    var
        Job: Record "LT SVR Job" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('Where(Customer No.=Filter(C1))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;
}
