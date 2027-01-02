// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76090 "LT SVR Job" (file SetViewMalformedRecRef.al)
// Probe: Views of three or more conditions where one is malformed: which conditions survive, what GetView shows, which rows Count sees. Record and RecordRef; the prior filter is Customer No.=C2.
// Facts (BC 27.5, 28.5 and 29.0 gave the same result in every cell; the record carried the filter Customer No.=C2 before each call; companion of SetViewMalformed.al, runner issue 9990):
//   The same cells give the same result on a Record, a temporary Record, a RecordRef and a temporary RecordRef, inside a TryFunction whose result is used, and inside the OnRun of a codeunit started by a guarded if Codeunit.Run.
//   Raises at the SetView call with "Invalid expression of type: table view." and the view text after a backslash (code DB:Ok); the record keeps its earlier view and filter: an empty WHERE() (also lower case, with SORTING, with a space); a condition without FILTER( or CONST( after the field, quoted or range value included (WHERE(Customer No.='C1'), WHERE(Customer No.=C1..C3), WHERE(Field2=C1), WHERE(Area=N)); WHERE(=CONST(C1)), WHERE(=FILTER()), =FILTER(X) and an empty field name; FILTERS() and WHERE(Customer No.=FILTERS()); NFILTER(...); a stray closing parenthesis after or before the view; an unclosed FILTER(; a misspelled keyword; plain text.
//   Does not raise, the condition is dropped: a field that is not in the table in FILTER( or CONST( (also Field99, lower case, with SORTING); a stray opening parenthesis before WHERE((; SORTING with no such key. A view that keeps no condition replaces the earlier filter (Count sees every row); the empty string clears the view.
//   Applies, no error: lower and mixed case keywords, a quoted value in FILTER('C1'), a range FILTER(C1..C3), Field2=FILTER(C1), FILTER() with nothing inside (written back as FILTER(==)) next to another valid condition, a caption in place of the field name (GetView writes the caption).
//   Views of three or more conditions: a condition with an unknown field is dropped and the others apply, in the first, middle or last place, also when two are dropped or all three; a duplicate comma is accepted; a condition without a keyword, an empty field name, a trailing comma, a missing comma, an unclosed or a stray parenthesis in one condition raise and none of the conditions applies; with the same field twice the later wins. A try-function whose SetView raises ends there (the statement after it does not run), the result is false and GetLastErrorText and code are those of the direct call.
//   In the OnRun of a codeunit with TableNo, a successful SetView changes the filters of the record passed by the caller; through RecordRef.GetTable(Rec) it does not.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what they produced. The corpus CI matrix confirms.
// BC versions: 27, 28 and 29

codeunit 76097 "LT SVR Multi Record"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(var Job: Record "LT SVR Job")
    begin
        Job.DeleteAll();
        Add('A', 'C1', 1, 'N');
        Add('B', 'C2', 2, 'S');
        Add('C', 'C1', 0, 'N');
        Add('D', 'C1', 4, 'S');
        Commit();
        Job.SetRange("Customer No.", 'C2');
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
    local procedure TrySetView(var Job: Record "LT SVR Job"; View: Text)
    begin
        Job.SetView(View);
    end;

    [TryFunction]
    local procedure TryView(var Job: Record "LT SVR Job"; var Result: Text)
    begin
        Result := Job.GetView();
    end;

    [TryFunction]
    local procedure TryFilters(var Job: Record "LT SVR Job"; var Result: Text)
    begin
        Result := Job.GetFilters();
    end;

    [TryFunction]
    local procedure TryCount(var Job: Record "LT SVR Job"; var Result: Integer)
    begin
        Result := Job.Count();
    end;

    [TryFunction]
    local procedure TryFindFirst(var Job: Record "LT SVR Job"; var Result: Text)
    begin
        if Job.FindFirst() then
            Result := Job.Code
        else
            Result := 'not found';
    end;

    // What the record holds after the SetView call: GetView, GetFilters, then the first reads (Count, FindFirst).
    local procedure ObserveAfter(var Job: Record "LT SVR Job"; var Observer: Codeunit "Probe Observer")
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
    procedure SetView_Valid3()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Customer No.: C1, Amount: >0');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFirst()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuch=FILTER(X),Customer No.=FILTER(C1),Amount=FILTER(>0))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Customer No.: C1, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownMiddle()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Code=FILTER(A|B|C),NoSuch=FILTER(X),Amount=FILTER(>0))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownLast()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),NoSuch=FILTER(X))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Code: A|B|C, Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownMiddleConst()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Code=FILTER(A|B|C),NoSuch=CONST(X),Amount=FILTER(>0))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFirstAndLast()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuch=FILTER(X),Customer No.=FILTER(C1),Other=FILTER(Y))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_AllUnknown()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(NoSuch=FILTER(X),Other=FILTER(Y),Third=FILTER(Z))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NoKeywordFirst()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Code=A,Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=A,Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NoKeywordMiddle()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=C1,Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=C1,Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NoKeywordLast()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=1)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyNameMiddle()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Code=FILTER(A|B|C),=FILTER(X),Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),=FILTER(X),Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_TrailingComma()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),)');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_DoubleComma()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),,Amount=FILTER(>0))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Code: A|B|C, Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_MissingComma()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Code=FILTER(A|B|C) Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C) Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnclosedMiddle()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1,Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1,Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_StrayCloseMiddle()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1)),Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1)),Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CaptionMiddle()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Code=FILTER(A|B|C),Area=FILTER(N),Amount=FILTER(>0))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0),Area=FILTER(N))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0, Area: N');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CaptionMiddleNoKeyword()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        asserterror Job.SetView('WHERE(Code=FILTER(A|B|C),Area=N,Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Area=N,Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownMiddleSorting()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('VERSION(1) SORTING(Customer No.) WHERE(Code=FILTER(A|B|C),NoSuch=FILTER(X),Amount=FILTER(>0))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Customer No.) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownMiddleSortingUnknown()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('SORTING(NoSuchKey) WHERE(Code=FILTER(A|B|C),NoSuch=FILTER(X),Amount=FILTER(>0))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SameFieldTwice()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Customer No.=FILTER(C1),Customer No.=FILTER(C2),Amount=FILTER(>0))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Customer No.: C2, Amount: >0');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FourOneUnknownTwice()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(Job);
        Observer.Observe('before', Job.GetView());
        Job.SetView('WHERE(Code=FILTER(A|B|C),NoSuch=FILTER(X),Customer No.=FILTER(C1),Other=FILTER(Y))');
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Code: A|B|C, Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;
}

codeunit 76098 "LT SVR Multi RecordRef"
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
    procedure SetView_Valid3()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Customer No.: C1, Amount: >0');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFirst()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(NoSuch=FILTER(X),Customer No.=FILTER(C1),Amount=FILTER(>0))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Customer No.: C1, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownMiddle()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Code=FILTER(A|B|C),NoSuch=FILTER(X),Amount=FILTER(>0))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownLast()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),NoSuch=FILTER(X))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Code: A|B|C, Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownMiddleConst()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Code=FILTER(A|B|C),NoSuch=CONST(X),Amount=FILTER(>0))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownFirstAndLast()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(NoSuch=FILTER(X),Customer No.=FILTER(C1),Other=FILTER(Y))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_AllUnknown()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(NoSuch=FILTER(X),Other=FILTER(Y),Third=FILTER(Z))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NoKeywordFirst()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Code=A,Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=A,Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NoKeywordMiddle()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=C1,Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=C1,Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NoKeywordLast()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=1)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyNameMiddle()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Code=FILTER(A|B|C),=FILTER(X),Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),=FILTER(X),Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_TrailingComma()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),)');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_DoubleComma()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),,Amount=FILTER(>0))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Code: A|B|C, Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_MissingComma()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Code=FILTER(A|B|C) Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C) Customer No.=FILTER(C1),Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnclosedMiddle()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1,Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1,Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_StrayCloseMiddle()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1)),Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1)),Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CaptionMiddle()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Code=FILTER(A|B|C),Area=FILTER(N),Amount=FILTER(>0))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0),Area=FILTER(N))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0, Area: N');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CaptionMiddleNoKeyword()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        asserterror RecRef.SetView('WHERE(Code=FILTER(A|B|C),Area=N,Amount=FILTER(>0))');
        Observer.ObserveError('setview');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=FILTER(A|B|C),Area=N,Amount=FILTER(>0))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownMiddleSorting()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('VERSION(1) SORTING(Customer No.) WHERE(Code=FILTER(A|B|C),NoSuch=FILTER(X),Amount=FILTER(>0))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Customer No.) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownMiddleSortingUnknown()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('SORTING(NoSuchKey) WHERE(Code=FILTER(A|B|C),NoSuch=FILTER(X),Amount=FILTER(>0))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Code: A|B|C, Amount: >0');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SameFieldTwice()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Customer No.=FILTER(C1),Customer No.=FILTER(C2),Amount=FILTER(>0))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2),Amount=FILTER(>0))');
        Observer.Expect('filters', 'Customer No.: C2, Amount: >0');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FourOneUnknownTwice()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(RecRef);
        Observer.Observe('before', RecRef.GetView());
        RecRef.SetView('WHERE(Code=FILTER(A|B|C),NoSuch=FILTER(X),Customer No.=FILTER(C1),Other=FILTER(Y))');
        ObserveAfter(RecRef, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Code: A|B|C, Customer No.: C1');
        Observer.Expect('count', '2');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;
}
