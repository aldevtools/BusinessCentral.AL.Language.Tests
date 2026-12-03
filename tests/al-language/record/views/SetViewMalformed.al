// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained table 74009 and codeunit 74010
// Probe (al-runner issue 9990): written against a local BC 29.0 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts (BC 27.5, 28.5 and 29.0 gave the same result in every cell; the record carried the filter Customer No.=C2 before each call):
//   SetView raises at the call, not at the first read, with "Invalid expression of type: table view." and the view text after a backslash (code DB:Ok), for: an empty WHERE(), also with SORTING or VERSION before it or a space inside; a condition without FILTER( or CONST( after the field (WHERE(NoSuchField=X1), WHERE(Customer No.=C1), the issue's WHERE(NFILTER(o.=X1))); an empty field name; WHERE(Customer No.=); WHERE(Customer No.); a missing closing parenthesis; WHERE without parentheses; a misspelled keyword (WHERES, SORTIN, FILTERS); plain text. After the error the record keeps its earlier view and filter and Count and FindFirst read them.
//   SetView does not raise, and the condition is dropped: a field that is not a field of the table, in a FILTER( or CONST( condition (also Field99, a name with dots or parentheses); the view then holds no WHERE and Count sees every row. Other conditions of the same view still apply, and a view of only unknown parts replaces the earlier filter. SORTING with no such key does not raise and keeps the clustered key. An empty string clears the view.
//   Valid views, lower case keywords and a field name that is a prefix of a real field name (Customer for Customer No.) apply. FILTER() with nothing inside applies the filter ==.
// Not measured: RecordRef.SetView and the other callers of a view (Page SetTableView, Report SetTableView, Query filters); a temporary record; a field of a table extension, a FlowField or a field with a caption that differs from its name; views in the numeric form (Field2=1(C1)) with a malformed condition; the call stack of the error; a try-function that wraps the call; BC builds other than 27.5, 28.5 and 29.0 on Linux.
// BC versions: 27, 28 and 29 (measured locally with the same result; the corpus CI matrix confirms)

table 74009 "LT SVM Job"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Customer No."; Code[20]) { }
        field(3; Amount; Integer) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByCustomer; "Customer No.") { }
    }
}

codeunit 74010 "LT SetView Malformed"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(var Job: Record "LT SVM Job")
    begin
        Job.DeleteAll();
        Add('A', 'C1', 1);
        Add('B', 'C2', 2);
        Add('C', 'C1', 3);
        Commit();
        Job.SetRange("Customer No.", 'C2');
    end;

    local procedure Add(Code: Code[20]; CustomerNo: Code[20]; Amount: Integer)
    var
        Job: Record "LT SVM Job";
    begin
        Job.Code := Code;
        Job."Customer No." := CustomerNo;
        Job.Amount := Amount;
        Job.Insert();
    end;

    [TryFunction]
    local procedure TrySetView(var Job: Record "LT SVM Job"; View: Text)
    begin
        Job.SetView(View);
    end;

    [TryFunction]
    local procedure TryView(var Job: Record "LT SVM Job"; var Result: Text)
    begin
        Result := Job.GetView();
    end;

    [TryFunction]
    local procedure TryFilters(var Job: Record "LT SVM Job"; var Result: Text)
    begin
        Result := Job.GetFilters();
    end;

    [TryFunction]
    local procedure TryCount(var Job: Record "LT SVM Job"; var Result: Integer)
    begin
        Result := Job.Count();
    end;

    [TryFunction]
    local procedure TryFindFirst(var Job: Record "LT SVM Job"; var Result: Text)
    begin
        if Job.FindFirst() then
            Result := Job.Code
        else
            Result := 'not found';
    end;

    // What the record holds after the SetView call: GetView, GetFilters, then the first reads (Count, FindFirst).
    local procedure ObserveAfter(var Job: Record "LT SVM Job"; var Observer: Codeunit "Probe Observer")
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
        Job: Record "LT SVM Job";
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
    procedure SetView_EmptyWhereWithSorting()
    var
        Job: Record "LT SVM Job";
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
    procedure SetView_EmptyWhereWithVersion()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('VERSION(1) SORTING(Code) WHERE()');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\VERSION(1) SORTING(Code) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldFilter()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuchField=FILTER(X))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldConst()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuchField=CONST(X))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldNumber()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Field99=FILTER(X))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldNameWithDot()
    var
        Job: Record "LT SVM Job";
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
    procedure SetView_UnknownFieldAfterValid()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER(C1),NoSuchField=FILTER(X))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldBeforeValid()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuchField=FILTER(X),Customer No.=FILTER(C1))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldWithSorting()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('SORTING(Code) WHERE(NoSuchField=FILTER(X))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValidFilter()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER(C1))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValidConst()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=CONST(C1))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValidFieldNumber()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Field2=FILTER(C1))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValidWithSortingAndVersion()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SortingUnknownKey()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('SORTING(NoSuchField) WHERE(Customer No.=FILTER(C1))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SortingUnknownKeyOnly()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('SORTING(NoSuchField)');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_MisspelledWhere()
    var
        Job: Record "LT SVM Job";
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
    procedure SetView_MisspelledSorting()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('SORTIN(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTIN(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_MisspelledFilter()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=FILTERS(C1))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=FILTERS(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_LowerCaseKeywords()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('where(Customer No.=filter(C1))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_WhereWithoutParentheses()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE Customer No.=FILTER(C1)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE Customer No.=FILTER(C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_WhereUnclosed()
    var
        Job: Record "LT SVM Job";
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
    procedure SetView_WhereWithoutOperator()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldDotted()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(No.Such=FILTER(X))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldTrailingDot()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuch.=FILTER(X))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldOpenParen()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuch(o=FILTER(X))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldCloseParen()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuch)o=FILTER(X))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFieldNoKeyword()
    var
        Job: Record "LT SVM Job";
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
    procedure SetView_UnknownFieldPrefixOfReal()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer=FILTER(C1))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyFieldName()
    var
        Job: Record "LT SVM Job";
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
    procedure SetView_ValidFieldNoKeyword()
    var
        Job: Record "LT SVM Job";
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
    procedure SetView_ValidFieldLowerCase()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(customer no.=FILTER(C1))');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyWhereWithSpace()
    var
        Job: Record "LT SVM Job";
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
    procedure SetView_EmptyFilterValue()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER())');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(==))');
        Observer.Expect('filters', 'Customer No.: ==');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_WhereWithoutValue()
    var
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Customer No.=)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=)');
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
        Job: Record "LT SVM Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('');
        Observer.Observe('setview', 'no error');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview', 'no error');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_OnlyText()
    var
        Job: Record "LT SVM Job";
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
}
