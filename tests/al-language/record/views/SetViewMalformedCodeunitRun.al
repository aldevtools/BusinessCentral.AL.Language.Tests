// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76090 "LT SVR Job" (file SetViewMalformedRecRef.al)
// Probe: A malformed SetView inside the OnRun of a codeunit called in a guarded if Codeunit.Run(...): the result, the error text and code, and the view and filters of the caller record after the call. The view travels in the Note field.
// Facts (BC 27.5, 28.5 and 29.0 gave the same result in every cell; the record carried the filter Customer No.=C2 before each call; companion of SetViewMalformed.al, runner issue 9990):
//   The same cells give the same result on a Record, a temporary Record, a RecordRef and a temporary RecordRef, inside a TryFunction whose result is used, and inside the OnRun of a codeunit started by a guarded if Codeunit.Run.
//   Raises at the SetView call with "Invalid expression of type: table view." and the view text after a backslash (code DB:Ok); the record keeps its earlier view and filter: an empty WHERE() (also lower case, with SORTING, with a space); a condition without FILTER( or CONST( after the field, quoted or range value included (WHERE(Customer No.='C1'), WHERE(Customer No.=C1..C3), WHERE(Field2=C1), WHERE(Area=N)); WHERE(=CONST(C1)), WHERE(=FILTER()), =FILTER(X) and an empty field name; FILTERS() and WHERE(Customer No.=FILTERS()); NFILTER(...); a stray closing parenthesis after or before the view; an unclosed FILTER(; a misspelled keyword; plain text.
//   Does not raise, the condition is dropped: a field that is not in the table in FILTER( or CONST( (also Field99, lower case, with SORTING); a stray opening parenthesis before WHERE((; SORTING with no such key. A view that keeps no condition replaces the earlier filter (Count sees every row); the empty string clears the view.
//   Applies, no error: lower and mixed case keywords, a quoted value in FILTER('C1'), a range FILTER(C1..C3), Field2=FILTER(C1), FILTER() with nothing inside (written back as FILTER(==)) next to another valid condition, a caption in place of the field name (GetView writes the caption).
//   Views of three or more conditions: a condition with an unknown field is dropped and the others apply, in the first, middle or last place, also when two are dropped or all three; a duplicate comma is accepted; a condition without a keyword, an empty field name, a trailing comma, a missing comma, an unclosed or a stray parenthesis in one condition raise and none of the conditions applies; with the same field twice the later wins. A try-function whose SetView raises ends there (the statement after it does not run), the result is false and GetLastErrorText and code are those of the direct call.
//   In the OnRun of a codeunit with TableNo, a successful SetView changes the filters of the record passed by the caller; through RecordRef.GetTable(Rec) it does not.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what they produced. The corpus CI matrix confirms.
// BC versions: 27, 28 and 29

codeunit 76101 "LT SVR Runner Record"
{
    TableNo = "LT SVR Job";

    trigger OnRun()
    begin
        Rec.SetView(Rec.Note);
    end;
}

codeunit 76102 "LT SVR Runner RecordRef"
{
    TableNo = "LT SVR Job";

    trigger OnRun()
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        RecRef.SetView(Rec.Note);
    end;
}

codeunit 76103 "LT SVR Run Record"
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
    procedure CodeunitRun_EmptyWhere()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE()';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE()');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_NFilterDot()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(NFILTER(o.=X1))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE(NFILTER(o.=X1))');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_NoKeyword()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(NoSuchField=X1)';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE(NoSuchField=X1)');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_UnknownFilter()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(NoSuchField=FILTER(X))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'Yes');
        Observer.Expect('error_text', '');
        Observer.Expect('error_code', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_StrayCloseAfter()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(Customer No.=FILTER(C1)))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE(Customer No.=FILTER(C1)))');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_Garbage()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'garbage';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\garbage');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_EmptyString()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := '';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'Yes');
        Observer.Expect('error_text', '');
        Observer.Expect('error_code', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Code)');
        Observer.Expect('filters', '');
        Observer.Expect('count', '4');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_ValidFilter()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(Customer No.=FILTER(C1))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'Yes');
        Observer.Expect('error_text', '');
        Observer.Expect('error_code', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_EqConstNoField()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(=CONST(C1))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE(=CONST(C1))');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_LowerWhereFilter()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'where(Customer No.=filter(C1))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner Record", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'Yes');
        Observer.Expect('error_text', '');
        Observer.Expect('error_code', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('filters', 'Customer No.: C1');
        Observer.Expect('count', '3');
        Observer.Expect('find_first', 'A');
        Observer.Verify();
    end;
}

codeunit 76104 "LT SVR Run RecordRef"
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
    procedure CodeunitRun_EmptyWhere()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE()';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE()');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_NFilterDot()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(NFILTER(o.=X1))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE(NFILTER(o.=X1))');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_NoKeyword()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(NoSuchField=X1)';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE(NoSuchField=X1)');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_UnknownFilter()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(NoSuchField=FILTER(X))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'Yes');
        Observer.Expect('error_text', '');
        Observer.Expect('error_code', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_StrayCloseAfter()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(Customer No.=FILTER(C1)))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE(Customer No.=FILTER(C1)))');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_Garbage()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'garbage';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\garbage');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_EmptyString()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := '';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'Yes');
        Observer.Expect('error_text', '');
        Observer.Expect('error_code', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_ValidFilter()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(Customer No.=FILTER(C1))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'Yes');
        Observer.Expect('error_text', '');
        Observer.Expect('error_code', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_EqConstNoField()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'WHERE(=CONST(C1))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'No');
        Observer.Expect('error_text', 'Invalid expression of type: table view.\WHERE(=CONST(C1))');
        Observer.Expect('error_code', 'DB:Ok');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure CodeunitRun_LowerWhereFilter()
    var
        Job: Record "LT SVR Job";
        Observer: Codeunit "Probe Observer";
        Succeeded: Boolean;
    begin
        Seed(Job);
        Job.Note := 'where(Customer No.=filter(C1))';
        Observer.Observe('before', Job.GetView());
        Succeeded := Codeunit.Run(Codeunit::"LT SVR Runner RecordRef", Job);
        Observer.Observe('result', Format(Succeeded));
        Observer.Observe('error_text', GetLastErrorText());
        Observer.Observe('error_code', GetLastErrorCode());
        ObserveAfter(Job, Observer);
        Observer.Expect('before', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('result', 'Yes');
        Observer.Expect('error_text', '');
        Observer.Expect('error_code', '');
        Observer.Expect('view', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))');
        Observer.Expect('filters', 'Customer No.: C2');
        Observer.Expect('count', '1');
        Observer.Expect('find_first', 'B');
        Observer.Verify();
    end;
}
