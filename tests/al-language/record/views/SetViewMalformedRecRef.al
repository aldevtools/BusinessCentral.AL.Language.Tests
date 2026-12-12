// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-setview-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76090 "LT SVR Job" (file SetViewMalformedRecRef.al)
// Probe: RecordRef.SetView with the malformed views of SetViewMalformed.al (empty WHERE, no keyword, unknown field, stray parenthesis, caption), on a real table and on a temporary one. The prior filter is Customer No.=C2.
// Facts (BC 27.5, 28.5 and 29.0 gave the same result in every cell; the record carried the filter Customer No.=C2 before each call; companion of SetViewMalformed.al, runner issue 9990):
//   The same cells give the same result on a Record, a temporary Record, a RecordRef and a temporary RecordRef, inside a TryFunction whose result is used, and inside the OnRun of a codeunit started by a guarded if Codeunit.Run.
//   Raises at the SetView call with "Invalid expression of type: table view." and the view text after a backslash (code DB:Ok); the record keeps its earlier view and filter: an empty WHERE() (also lower case, with SORTING, with a space); a condition without FILTER( or CONST( after the field, quoted or range value included (WHERE(Customer No.='C1'), WHERE(Customer No.=C1..C3), WHERE(Field2=C1), WHERE(Area=N)); WHERE(=CONST(C1)), WHERE(=FILTER()), =FILTER(X) and an empty field name; FILTERS() and WHERE(Customer No.=FILTERS()); NFILTER(...); a stray closing parenthesis after or before the view; an unclosed FILTER(; a misspelled keyword; plain text.
//   Does not raise, the condition is dropped: a field that is not in the table in FILTER( or CONST( (also Field99, lower case, with SORTING); a stray opening parenthesis before WHERE((; SORTING with no such key. A view that keeps no condition replaces the earlier filter (Count sees every row); the empty string clears the view.
//   Applies, no error: lower and mixed case keywords, a quoted value in FILTER('C1'), a range FILTER(C1..C3), Field2=FILTER(C1), FILTER() with nothing inside (written back as FILTER(==)) next to another valid condition, a caption in place of the field name (GetView writes the caption).
//   Views of three or more conditions: a condition with an unknown field is dropped and the others apply, in the first, middle or last place, also when two are dropped or all three; a duplicate comma is accepted; a condition without a keyword, an empty field name, a trailing comma, a missing comma, an unclosed or a stray parenthesis in one condition raise and none of the conditions applies; with the same field twice the later wins. A try-function whose SetView raises ends there (the statement after it does not run), the result is false and GetLastErrorText and code are those of the direct call.
//   In the OnRun of a codeunit with TableNo, a successful SetView changes the filters of the record passed by the caller; through RecordRef.GetTable(Rec) it does not.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what they produced. The corpus CI matrix confirms.
// BC versions: 27, 28 and 29

table 76090 "LT SVR Job"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Customer No."; Code[20]) { }
        field(3; Amount; Integer) { }
        field(4; Region; Code[10]) { Caption = 'Area'; }
        field(5; Note; Text[250]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByCustomer; "Customer No.") { }
    }
}

codeunit 76091 "LT SVR RecordRef"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(var RecRef: RecordRef)
    var
        Job: Record "LT SVR Job";
    begin
        Job.DeleteAll();
        Add('A', 'C1', 1, 'N');
        Add('B', 'C2', 2, 'S');
        Add('C', 'C1', 0, 'N');
        Add('D', 'C1', 4, 'S');
        Commit();
        RecRef.Open(Database::"LT SVR Job");
        RecRef.Field(Job.FieldNo("Customer No.")).SetRange('C2');
    end;

    local procedure Add(Code: Code[20]; CustomerNo: Code[20]; Amount: Integer; Region: Code[10])
    var
        Job: Record "LT SVR Job";
    begin
        Job.Code := Code;
        Job."Customer No." := CustomerNo;
        Job.Amount := Amount;
        Job.Region := Region;
        Job.Insert();
    end;

    [TryFunction]
    local procedure TrySetView(var RecRef: RecordRef; View: Text)
    begin
        RecRef.SetView(View);
    end;

    [TryFunction]
    local procedure TryView(var RecRef: RecordRef; var Result: Text)
    begin
        Result := RecRef.GetView();
    end;

    [TryFunction]
    local procedure TryFilters(var RecRef: RecordRef; var Result: Text)
    begin
        Result := RecRef.GetFilters();
    end;

    [TryFunction]
    local procedure TryCount(var RecRef: RecordRef; var Result: Integer)
    begin
        Result := RecRef.Count();
    end;

    [TryFunction]
    local procedure TryFindFirst(var RecRef: RecordRef; var Result: Text)
    begin
        if RecRef.FindFirst() then
            Result := Format(RecRef.Field(1).Value)
        else
            Result := 'not found';
    end;

    // What the record holds after the SetView call: GetView, GetFilters, then the first reads (Count, FindFirst).
    local procedure ObserveAfter(var RecRef: RecordRef; var Observer: Codeunit "Probe Observer")
    var
        Text: Text;
        Number: Integer;
    begin
        if TryView(RecRef, Text) then
            Observer.Observe('view', Text)
        else
            Observer.ObserveError('view_err');
        if TryFilters(RecRef, Text) then
            Observer.Observe('filters', Text)
        else
            Observer.ObserveError('filters_err');
        if TryCount(RecRef, Number) then
            Observer.Observe('count', Format(Number))
        else
            Observer.ObserveError('count_err');
        if TryFindFirst(RecRef, Text) then
            Observer.Observe('find_first', Text)
        else
            Observer.ObserveError('find_first_err');
    end;

    [Test]
    procedure SetView_EmptyWhere()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE()');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('SORTING(Code) WHERE()');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE( )');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(NFILTER(o.=X1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(NoSuchField=X1)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=C1)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(NoSuchField=FILTER(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(NoSuchField=CONST(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Field99=FILTER(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('SORTING(Code) WHERE(NoSuchField=FILTER(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(=FILTER(X))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('=FILTER(X)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=FILTER(C1)))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=FILTER(C1)) )');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE((Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView(')WHERE(Customer No.=FILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=FILTER(C1)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER((C1)))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Area=FILTER(N))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Region=FILTER(N))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Area=N)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Area=FILTER(N)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=NFILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('SORTING(NoSuchField)');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERES(Customer No.=FILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('garbage');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=CONST(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(''C1''))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=''C1'')');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(C1..C3))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=C1..C3)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Field2=C1)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Field2=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(=CONST(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(=FILTER())');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=FILTERS())');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('FILTERS()');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Field99=FILTER(X),Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(C1),Field99=FILTER(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Field99=FILTER(),Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(C1),Amount=FILTER())');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Amount=FILTER(),Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('where(Customer No.=filter(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('where(Customer No.=const(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('sorting(Code) where(Customer No.=filter(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('sorting(Code)');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('where()');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('where(NoSuchField=filter(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('Where(Customer No.=Filter(C1))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;
}

codeunit 76092 "LT SVR RecordRef Temp"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(var RecRef: RecordRef)
    var
        Job: Record "LT SVR Job";
    begin
        RecRef.Open(Database::"LT SVR Job", true);
        Add(RecRef, 'A', 'C1', 1, 'N');
        Add(RecRef, 'B', 'C2', 2, 'S');
        Add(RecRef, 'C', 'C1', 0, 'N');
        Add(RecRef, 'D', 'C1', 4, 'S');
        RecRef.Reset();
        RecRef.Field(Job.FieldNo("Customer No.")).SetRange('C2');
    end;

    local procedure Add(var RecRef: RecordRef; Code: Code[20]; CustomerNo: Code[20]; Amount: Integer; Region: Code[10])
    begin
        RecRef.Init();
        RecRef.Field(1).Value := Code;
        RecRef.Field(2).Value := CustomerNo;
        RecRef.Field(3).Value := Amount;
        RecRef.Field(4).Value := Region;
        RecRef.Insert();
    end;

    [TryFunction]
    local procedure TrySetView(var RecRef: RecordRef; View: Text)
    begin
        RecRef.SetView(View);
    end;

    [TryFunction]
    local procedure TryView(var RecRef: RecordRef; var Result: Text)
    begin
        Result := RecRef.GetView();
    end;

    [TryFunction]
    local procedure TryFilters(var RecRef: RecordRef; var Result: Text)
    begin
        Result := RecRef.GetFilters();
    end;

    [TryFunction]
    local procedure TryCount(var RecRef: RecordRef; var Result: Integer)
    begin
        Result := RecRef.Count();
    end;

    [TryFunction]
    local procedure TryFindFirst(var RecRef: RecordRef; var Result: Text)
    begin
        if RecRef.FindFirst() then
            Result := Format(RecRef.Field(1).Value)
        else
            Result := 'not found';
    end;

    // What the record holds after the SetView call: GetView, GetFilters, then the first reads (Count, FindFirst).
    local procedure ObserveAfter(var RecRef: RecordRef; var Observer: Codeunit "Probe Observer")
    var
        Text: Text;
        Number: Integer;
    begin
        if TryView(RecRef, Text) then
            Observer.Observe('view', Text)
        else
            Observer.ObserveError('view_err');
        if TryFilters(RecRef, Text) then
            Observer.Observe('filters', Text)
        else
            Observer.ObserveError('filters_err');
        if TryCount(RecRef, Number) then
            Observer.Observe('count', Format(Number))
        else
            Observer.ObserveError('count_err');
        if TryFindFirst(RecRef, Text) then
            Observer.Observe('find_first', Text)
        else
            Observer.ObserveError('find_first_err');
    end;

    [Test]
    procedure SetView_EmptyWhere()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE()');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('SORTING(Code) WHERE()');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE( )');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(NFILTER(o.=X1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(NoSuchField=X1)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=C1)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(NoSuchField=FILTER(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(NoSuchField=CONST(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Field99=FILTER(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('SORTING(Code) WHERE(NoSuchField=FILTER(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(=FILTER(X))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('=FILTER(X)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=FILTER(C1)))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=FILTER(C1)) )');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE((Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView(')WHERE(Customer No.=FILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=FILTER(C1)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER((C1)))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Area=FILTER(N))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Region=FILTER(N))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Area=N)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Area=FILTER(N)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=NFILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('SORTING(NoSuchField)');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERES(Customer No.=FILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('garbage');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=CONST(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(''C1''))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=''C1'')');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(C1..C3))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=C1..C3)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Field2=C1)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Field2=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(=CONST(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(=FILTER())');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Customer No.=FILTERS())');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('FILTERS()');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Field99=FILTER(X),Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(C1),Field99=FILTER(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Field99=FILTER(),Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(C1),Amount=FILTER())');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Amount=FILTER(),Customer No.=FILTER(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('where(Customer No.=filter(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('where(Customer No.=const(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('sorting(Code) where(Customer No.=filter(C1))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('sorting(Code)');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('where()');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('where(NoSuchField=filter(X))');
        ObserveAfter(RecRef, Observer);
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
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('Where(Customer No.=Filter(C1))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;
}
