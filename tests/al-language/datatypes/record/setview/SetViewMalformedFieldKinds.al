// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160)
// Area: Record.SetView with a malformed or unusual view on fields of every kind and with names, values and blanks the companion files
//   (SetViewMalformed*.al) do not have. Each test has the filter Customer No.=C2 before the call. One view, one test.
//   Fields: Code, Integer, Decimal, Option, Date, Boolean, Text, FlowField, FlowFilter, a field of a table extension, SystemId and
//   SystemCreatedAt, a caption, Field<n>. Names of no field: with a blank, dot, hyphen, apostrophe, quotes, umlaut or parentheses.
//   Forms: no value, no operator, no keyword (a value, 0, 1, quoted, a range), FILTERS, NFILTER, WHERES, two conditions with one dropped, an
//   empty WHERE after SORTING, and blanks beside parentheses, commas and =.
// Facts:
//   A condition without FILTER( or CONST( raises for every kind of field and for every name, also of no field.
//   A condition on a name of no field is dropped, whatever characters the name has; the other condition applies.
//   A name that is the start of a field name or caption, in any case, is read as that field (the first one in the table for the start C);
//   timestamp is a field too. The same on a Record, a temporary Record and a RecordRef.
//   A blank beside a sign of the view changes nothing; a blank left out of a field name (Unit Cost(LCY)) names no field.
//   In a German session the sentence of the error is German.
// Not here: FilterPageBuilder.SetView, and three or more conditions (SetViewMalformedMulti.al).
// BC versions: 27.5+
// local object: the tests assert the names, captions, types and classes of the table's fields, and commit.

table 91249 "REC SetView Kinds Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Customer No."; Code[20]) { }
        field(3; Amount; Integer) { }
        field(4; Region; Code[10]) { Caption = 'Area'; }
        field(6; "Unit Cost (LCY)"; Decimal) { }
        field(7; Status; Option) { OptionMembers = Open,Released; }
        field(8; "Posted On"; Date) { }
        field(9; Price; Decimal) { }
        field(10; Open; Boolean) { }
        field(11; Name; Text[30]) { }
        field(12; Qty; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("REC SetView Kinds Row" where("Customer No." = field("Customer No.")));
        }
        field(13; "Row Filter"; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByCustomer; "Customer No.") { }
    }
}

tableextension 91250 "REC SetView Kinds Row Ext" extends "REC SetView Kinds Row"
{
    fields
    {
        field(91250; "Ext Value"; Code[20]) { }
    }
}

codeunit 91251 "REC SetView Kinds Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize(var Row: Record "REC SetView Kinds Row")
    begin
        Row.Reset();
        Row.DeleteAll();
        Add(Row, 'A', 'C1', 1, 'N');
        Add(Row, 'B', 'C2', 2, 'S');
        Add(Row, 'C', 'C1', 0, 'N');
        Add(Row, 'D', 'C1', 4, 'S');
        Row.SetRange("Customer No.", 'C2');
        Commit();
    end;

    local procedure Add(var Row: Record "REC SetView Kinds Row"; NewCode: Code[20]; CustomerNo: Code[20]; Amount: Integer; Region: Code[10])
    begin
        Row.Init();
        Row.Code := NewCode;
        Row."Customer No." := CustomerNo;
        Row.Amount := Amount;
        Row.Region := Region;
        Row."Ext Value" := CustomerNo;
        Row.Insert();
    end;

    // The view, the filters, the number of rows and the first row the record has after the SetView call.
    local procedure Observed(var Row: Record "REC SetView Kinds Row") Result: Text
    begin
        Result := Row.GetView() + '|' + Row.GetFilters() + '|' + Format(Row.Count());
        if Row.FindFirst() then
            Result += '|' + Row.Code;
    end;

    local procedure ObservedRef(var Ref: RecordRef) Result: Text
    begin
        Result := Ref.GetView() + '|' + Ref.GetFilters() + '|' + Format(Ref.Count());
        if Ref.FindFirst() then
            Result += '|' + Format(Ref.Field(1).Value());
    end;

    [Test]
    procedure Record_SetView_NoWhere_FILTER_X_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('=FILTER(X)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\=FILTER(X)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_CloseParenWHERE_CustomerNo_FILTER_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView(')WHERE(Customer No.=FILTER(C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\)WHERE(Customer No.=FILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_NFILTER_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Customer No.=NFILTER(C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=NFILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Customer No.=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Customer No.=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Code_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Code=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Code_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Code=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Code=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Amount_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Amount=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Amount=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Amount_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Amount=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Amount=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Region_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Region=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Region=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Region_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Region=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Region=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Area_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Area=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Area=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Field2_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Field2=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Field2=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Field3_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Field3=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Field3=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Customer_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Customer=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Customer_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Customer=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Customer_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Cust_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Cust=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Cust=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Cust_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Cust=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Cust=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Cust_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Cust=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_LowerCustomer_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(customer=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(customer=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_LowerCustomer_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(customer=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(customer=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_LowerCustomer_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(customer=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Am_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Am=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Am=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Am_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Am=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Am=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Are_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Are=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Are=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Are_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Are=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Are=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Reg_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Reg=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Reg=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Reg_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Reg=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Reg=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Nam_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Nam=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Nam=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Nam_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Nam=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Nam=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuch_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSpaceSuch_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(No Such=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(No Such=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchDot_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch.=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch.=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchParenX_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch(x)=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch(x)=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchParenX_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch(x)=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch(x)=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchParenX_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch(x)=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_NoSuchParenX_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),NoSuch(x)=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_QuotedNoSuch_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE("NoSuch"=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE("NoSuch"=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_QuotedNoSuch_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE("NoSuch"=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE("NoSuch"=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchApostropheS_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch''s=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch''s=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchApostropheS_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch''s=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch''s=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchApostropheS_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch''s=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_NoSuchApostropheS_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),NoSuch''s=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCY_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost (LCY)=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost (LCY)=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCY_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost (LCY)=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost (LCY)=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCYBlankNoValue_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost (LCY)=)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost (LCY)=)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCY_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost (LCY))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost (LCY))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCY_FILTERS_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost (LCY)=FILTERS())');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost (LCY)=FILTERS())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCY_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost (LCY)=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost (LCY)=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_UnitCostLCY_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Unit Cost (LCY)) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Unit Cost (LCY)) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Unit_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Unit_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Unit_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Unit=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(1))|Unit Cost (LCY): 1|0');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Status_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Status=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Status=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Status_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Status=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Status=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Status_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Status=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Status=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_PostedOn_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Posted On=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Posted On=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_PostedOn_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Posted On=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Posted On=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_PostedOn_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Posted On=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Posted On=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Price_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Price=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Price=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Price_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Price=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Price=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Price_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Price=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Price=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Open_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Open=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Open=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Open_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Open=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Open=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Open_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Open=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Open=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Name_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Name=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Name=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Name_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Name=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Name=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Name_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Name=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Name=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Qty_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Qty=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Qty=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Qty_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Qty=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Qty=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_QtyNoValue_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Qty=)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Qty=)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Qty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Qty)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Qty)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Qty_FILTERS_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Qty=FILTERS())');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Qty=FILTERS())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Qty_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Qty=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Qty=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_Qty_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Qty) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Qty) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RowFilter_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Row Filter=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Row Filter=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RowFilter_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Row Filter=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Row Filter=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RowFilterNoValue_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Row Filter=)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Row Filter=)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RowFilter_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Row Filter)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Row Filter)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RowFilter_FILTER_Empty_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Row Filter=FILTER())');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Row Filter=FILTER(==))|Row Filter: ==|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RowFilter_FILTERS_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Row Filter=FILTERS())');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Row Filter=FILTERS())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RowFilter_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Row Filter=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Row Filter=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_RowFilter_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Row Filter) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Row Filter) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Ext Value=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Ext Value=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Ext Value=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Ext Value=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValueNoValue_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Ext Value=)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Ext Value=)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Ext Value)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Ext Value)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_FILTER_Empty_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Ext Value=FILTER())');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(==))|Ext Value: ==|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_FILTERS_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Ext Value=FILTERS())');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Ext Value=FILTERS())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Ext Value=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Ext Value=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_ExtValue_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Ext Value) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Ext Value) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemId_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemId=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemId=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemId_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemId=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemId=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemIdNoValue_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemId=)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemId=)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemId_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemId)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemId)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemId_FILTERS_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemId=FILTERS())');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemId=FILTERS())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemId_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemId=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemId=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_SystemId_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(SystemId) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(SystemId) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemCreatedAt_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemCreatedAt=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemCreatedAt=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemCreatedAt_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemCreatedAt=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemCreatedAt=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemCreatedAtNoValue_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemCreatedAt=)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemCreatedAt=)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemCreatedAt_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemCreatedAt)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemCreatedAt)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemCreatedAt_FILTERS_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemCreatedAt=FILTERS())');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemCreatedAt=FILTERS())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_SystemCreatedAt_NFILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(SystemCreatedAt=NFILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(SystemCreatedAt=NFILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_SystemCreatedAt_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(SystemCreatedAt) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(SystemCreatedAt) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_DollarSystemId_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE($systemId=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE($systemId=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_DollarSystemId_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE($systemId=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE($systemId=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Timestamp_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(timestamp=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(timestamp=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Timestamp_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(timestamp=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(timestamp=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_1_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(1=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(1=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_1_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(1=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(1=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchHyphenX_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch-X=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch-X=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchHyphenX_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch-X=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch-X=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchHyphenX_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch-X=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_NoSuchHyphenX_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),NoSuch-X=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuUmlautCh_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSüch=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSüch=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuUmlautCh_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSüch=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSüch=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuUmlautCh_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSüch=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_NoSuUmlautCh_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),NoSüch=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UmlautGroesse_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Größe=C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Größe=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UmlautGroesse_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Größe=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Größe=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UmlautGroesse_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Größe=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_UmlautGroesse_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),Größe=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_0_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Customer No.=0)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.=0)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuch_0_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch=0)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch=0)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_NoSuch_FILTERBlank_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),NoSuch=FILTER (C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoNameBlank_FILTERBlank_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(=FILTER (C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER (C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_NoSuch_BlankFILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),NoSuch= FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoNameBlank_BlankFILTER_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(= FILTER(C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(= FILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_NoSuch_FILTER_C1_Blank_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),NoSuch=FILTER(C1) )');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoNameBlank_FILTER_C1_Blank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(=FILTER(C1) )');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER(C1) )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHEREBlank_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE ()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE ()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_BlankWHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView(' WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\ WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Empty_Blank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE() ');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE() ');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_BlankBlanksBlank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(  )');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(  )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_LowerWhere_Blank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('where( )');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\where( )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_Code_BlankNoBlankWHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Code)WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Code)WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_Code_BlankBlanksWHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Code)  WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Code)  WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_CustomerNo_And_Code_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Customer No.,Code) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Customer No.,Code) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_VERSION_1_SORTING_CustomerNo_And_Code_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('VERSION(1) SORTING(Customer No.,Code) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\VERSION(1) SORTING(Customer No.,Code) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_Code_WHERE_Blank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Code) WHERE( )');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Code) WHERE( )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERES_Amount_FILTER_abc_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERES(Amount=FILTER(abc))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERES(Amount=FILTER(abc))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuch_FILTER_X_And_ExtValue_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch=FILTER(X),Ext Value=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(C1))|Ext Value: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuch_FILTER_X_And_RowFilter_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch=FILTER(X),Row Filter=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Row Filter=FILTER(C1))|Row Filter: C1|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuch_FILTER_X_And_UnitCostLCY_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch=FILTER(X),Unit Cost (LCY)=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(1))|Unit Cost (LCY): 1|0');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuch_FILTER_X_And_Status_FILTER_Open_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch=FILTER(X),Status=FILTER(Open))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Status=FILTER(Open))|Status: Open|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuch_FILTER_X_And_Qty_FILTER_3_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch=FILTER(X),Qty=FILTER(3))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Qty=FILTER(3))|Qty: 3|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuch_FILTER_X_And_Open_FILTER_Yes_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch=FILTER(X),Open=FILTER(Yes))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Open=FILTER(true))|Open: Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_FILTER_C1_And_NoSuch_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Ext Value=FILTER(C1),NoSuch=FILTER(X))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(C1))|Ext Value: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RowFilter_FILTER_C1_And_NoSuch_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Row Filter=FILTER(C1),NoSuch=FILTER(X))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Row Filter=FILTER(C1))|Row Filter: C1|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCY_FILTER_1_And_NoSuch_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Unit Cost (LCY)=FILTER(1),NoSuch=FILTER(X))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(1))|Unit Cost (LCY): 1|0');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Status_FILTER_Open_And_NoSuch_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Status=FILTER(Open),NoSuch=FILTER(X))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Status=FILTER(Open))|Status: Open|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Qty_FILTER_3_And_NoSuch_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Qty=FILTER(3),NoSuch=FILTER(X))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Qty=FILTER(3))|Qty: 3|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Field99_FILTER_Empty_And_ExtValue_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Field99=FILTER(),Ext Value=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(C1))|Ext Value: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Field99_FILTER_X_And_UnitCostLCY_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Field99=FILTER(X),Unit Cost (LCY)=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(1))|Unit Cost (LCY): 1|0');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_QuotedC1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Ext Value=''C1'')');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Ext Value=''C1'')');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Status_1To2_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Status=1..2)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Status=1..2)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCY_Quoted1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost (LCY)=''1'')');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost (LCY)=''1'')');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Qty_1To2_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Qty=1..2)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Qty=1..2)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_FILTERS_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Ext Value=FILTERS(C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Ext Value=FILTERS(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCY_FILTERS_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost (LCY)=FILTERS(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost (LCY)=FILTERS(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RowFilter_FILTERS_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Row Filter=FILTERS(C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Row Filter=FILTERS(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERES_ExtValue_FILTER_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERES(Ext Value=FILTER(C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERES(Ext Value=FILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERES_UnitCostLCY_FILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERES(Unit Cost (LCY)=FILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERES(Unit Cost (LCY)=FILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTIN_Qty_WHERE_ExtValue_FILTER_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTIN(Qty) WHERE(Ext Value=FILTER(C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTIN(Qty) WHERE(Ext Value=FILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_CloseParenWHERE_ExtValue_FILTER_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView(')WHERE(Ext Value=FILTER(C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\)WHERE(Ext Value=FILTER(C1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHEREExtValue_FILTER_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE Ext Value=FILTER(C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE Ext Value=FILTER(C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHEREUnitCostLCY_FILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE Unit Cost (LCY)=FILTER(1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE Unit Cost (LCY)=FILTER(1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_OpenParenExtValue_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE((Ext Value=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code)||4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_OpenParenUnitCostLCY_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE((Unit Cost (LCY)=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code)||4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchHyphenXOpenParenO_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch-X(o=FILTER(X))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code)||4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchApostropheSOpenParenO_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch''s(o=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch''s(o=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuchCloseParenO_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(NoSuch)o=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(NoSuch)o=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_RegionOpenParenO_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Region(o=FILTER(X))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code)||4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHEREBlank_Blank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE ( )');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE ( )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_BlankNoSuchBlank_FILTER_X_And_BlankCustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE( NoSuch =FILTER(X), Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_BlankCustomerNoBlank_BlankC1Blank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE( Customer No. = C1 )');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE( Customer No. = C1 )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_BlankCustomerNoBlank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE( Customer No. )');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE( Customer No. )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_BlankUnitCostLCYBlank_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE( Unit Cost (LCY) =1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE( Unit Cost (LCY) =1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNoBlank_FILTER_C1_And_NoSuch_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No. =FILTER(C1),NoSuch=FILTER(X))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_BlankFILTERS_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Customer No.= FILTERS())');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.= FILTERS())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_Blank_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER( ))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(==))|Customer No.: ==|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_ExtValue_BlankFILTER_Empty_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Ext Value= FILTER())');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(==))|Ext Value: ==|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_BlankC1Blank_And_NoSuch_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER( C1 ),NoSuch=FILTER(X))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_NoSuch_FILTER_BlankXBlank_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),NoSuch=FILTER( X ))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_BlankCodeBlank_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING( Code ) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING( Code ) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_CustomerNo_And_BlankCode_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Customer No., Code) WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Customer No., Code) WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_SORTING_Code_WHERE_Empty_Blank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('SORTING(Code) WHERE() ');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\SORTING(Code) WHERE() ');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_VERSION_1_BlankNoBlankSORTING_Code_BlankNoBlankWHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('VERSION(1)SORTING(Code)WHERE()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\VERSION(1)SORTING(Code)WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_VERSIONBlank_1_SORTINGBlank_Code_WHEREBlank_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('VERSION (1) SORTING (Code) WHERE ()');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\VERSION (1) SORTING (Code) WHERE ()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERES_Blank_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERES( )');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERES( )');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERESBlank_Amount_FILTER_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERES (Amount=FILTER(1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERES (Amount=FILTER(1))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerBlank_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer =FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNoBlanksBlank_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Customer No.  =C1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Customer No.  =C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostTwoBlanksLCY_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost  (LCY)=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost  (LCY)=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostNoBlankLCY_1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Unit Cost(LCY)=1)');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(Unit Cost(LCY)=1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostNoBlankLCY_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Unit Cost(LCY)=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostNoBlankLCY_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Unit Cost(LCY)=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code)||4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_UnitCostLCYBlank_FILTER_1_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Unit Cost (LCY )=FILTER(1),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoSuch_FILTER_X_And_SystemId_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(NoSuch=FILTER(X),SystemId=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code)||4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Open_FILTER_X_And_CustomerNo_FILTER_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(Open=FILTER(X),Customer No.=FILTER(C1))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'The value "X" can''t be evaluated into type Boolean.');
        Observer.Expect('setview|code', 'InvalidFilterExpression:Evaluate');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Cust_FILTER_X_And_Region_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Cust=FILTER(X),Region=FILTER(N))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(X),Area=FILTER(N))|Customer No.: X, Area: N|0');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Region_FILTER_N_And_Cust_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Region=FILTER(N),Cust=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1),Area=FILTER(N))|Customer No.: C1, Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_CustomerNo_FILTER_C1_And_Cust_FILTER_C2_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Customer No.=FILTER(C1),Cust=FILTER(C2))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Co_FILTER_X_And_Code_FILTER_A_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Co=FILTER(X),Code=FILTER(A))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A))|Code: A|1|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_C_FILTER_X_And_Code_FILTER_A_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(C=FILTER(X),Code=FILTER(A))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A))|Code: A|1|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_C_FILTER_X_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(C=FILTER(X),Customer No.=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(X),Customer No.=FILTER(C1))|Code: X, Customer No.: C1|0');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Re_FILTER_X_And_Region_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Re=FILTER(X),Region=FILTER(N))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))|Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Ar_FILTER_X_And_Region_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Ar=FILTER(X),Region=FILTER(N))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))|Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordGerman_SetView_WHERE_NoSuch_FILTER_X_And_CustomerNo_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Language: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        Row.SetView('WHERE(NoSuch=FILTER(X),Customer No.=FILTER(C1))');
        GlobalLanguage(Language);
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordGerman_SetView_WHERE_CustomerNo_FILTER_C1_And_NoSuch_FILTER_X_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Language: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        Row.SetView('WHERE(Customer No.=FILTER(C1),NoSuch=FILTER(X))');
        GlobalLanguage(Language);
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordGerman_SetView_WHERE_Area_N_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Language: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.SetView('WHERE(Area=N)');
        Observer.ObserveError('setview');
        GlobalLanguage(Language);
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Ungültiger Ausdruck folgenden Typs: table view.\WHERE(Area=N)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure RecordGerman_SetView_WHERE_NoSuch_C1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Language: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.SetView('WHERE(NoSuch=C1)');
        Observer.ObserveError('setview');
        GlobalLanguage(Language);
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Ungültiger Ausdruck folgenden Typs: table view.\WHERE(NoSuch=C1)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure RecordGerman_SetView_WHERE_NoSuch_FILTER_X_And_Region_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Language: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        Row.SetView('WHERE(NoSuch=FILTER(X),Region=FILTER(N))');
        GlobalLanguage(Language);
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))|Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordGerman_SetView_WHERE_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Language: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.SetView('WHERE()');
        Observer.ObserveError('setview');
        GlobalLanguage(Language);
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Ungültiger Ausdruck folgenden Typs: table view.\WHERE()');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure RecordGerman_SetView_WHERE_CustomerNo_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Language: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.SetView('WHERE(Customer No.)');
        Observer.ObserveError('setview');
        GlobalLanguage(Language);
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Ungültiger Ausdruck folgenden Typs: table view.\WHERE(Customer No.)');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Cust_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Cust=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_Cust_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(Cust=FILTER(C1))');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_Cust_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Cust=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_LowerCustomer_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(customer=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_LowerCustomer_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(customer=FILTER(C1))');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_LowerCustomer_FILTER_C1_Sets()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(customer=FILTER(C1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1))|Customer No.: C1|3|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Are_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Are=FILTER(N))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))|Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_Are_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(Are=FILTER(N))');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))|Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_Are_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Are=FILTER(N))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))|Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Reg_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Reg=FILTER(N))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))|Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_Reg_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(Reg=FILTER(N))');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))|Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_Reg_FILTER_N_Sets()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Reg=FILTER(N))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N))|Area: N|2|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Am_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Am=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Amount=FILTER(1))|Amount: 1|1|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_Am_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(Am=FILTER(1))');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Amount=FILTER(1))|Amount: 1|1|A');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_Am_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Am=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Amount=FILTER(1))|Amount: 1|1|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Unit_FILTER_0_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Unit=FILTER(0))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(0))|Unit Cost (LCY): 0|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_Unit_FILTER_0_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(Unit=FILTER(0))');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(0))|Unit Cost (LCY): 0|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_Unit_FILTER_0_Sets()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Unit=FILTER(0))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(0))|Unit Cost (LCY): 0|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_C_FILTER_A_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(C=FILTER(A))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A))|Code: A|1|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_C_FILTER_A_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(C=FILTER(A))');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A))|Code: A|1|A');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_C_FILTER_A_Sets()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(C=FILTER(A))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A))|Code: A|1|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Timestamp_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(timestamp=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(timestamp=FILTER(1))|timestamp: 1|0');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_Timestamp_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(timestamp=FILTER(1))');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(timestamp=FILTER(1))|timestamp: 1|0');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_Timestamp_FILTER_1_Sets()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(timestamp=FILTER(1))');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(timestamp=FILTER(1))|timestamp: 1|0');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_Cust_FILTER_Empty_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Cust=FILTER())');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(==))|Customer No.: ==|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_Cust_FILTER_Empty_Sets()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(Cust=FILTER())');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(==))|Customer No.: ==|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_Cust_FILTER_Empty_Sets()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Row.SetView('WHERE(Cust=FILTER())');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(==))|Customer No.: ==|4|A');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoNameBlank_FILTER_C1OrC2_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(=FILTER(C1|C2))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER(C1|C2))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_NoNameBlank_FILTER_C1OrC2_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        asserterror Ref.SetView('WHERE(=FILTER(C1|C2))');
        Observer.ObserveError('setview');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER(C1|C2))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_NoNameBlank_FILTER_C1OrC2_Raises()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(=FILTER(C1|C2))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER(C1|C2))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoNameBlank_FILTER_QuotedC1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(=FILTER(''C1''))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER(''C1''))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_NoNameBlank_FILTER_QuotedC1_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        asserterror Ref.SetView('WHERE(=FILTER(''C1''))');
        Observer.ObserveError('setview');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER(''C1''))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_NoNameBlank_FILTER_QuotedC1_Raises()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(=FILTER(''C1''))');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=FILTER(''C1''))');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_WHERE_NoNameBlank_CONST_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(=CONST())');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=CONST())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_WHERE_NoNameBlank_CONST_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row";
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        Ref.GetTable(Row);
        asserterror Ref.SetView('WHERE(=CONST())');
        Observer.ObserveError('setview');
        Observer.Observe('record', ObservedRef(Ref));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=CONST())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;

    [Test]
    procedure TempRecord_SetView_WHERE_NoNameBlank_CONST_Empty_Raises()
    var
        Row: Record "REC SetView Kinds Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        asserterror Row.SetView('WHERE(=CONST())');
        Observer.ObserveError('setview');
        Observer.Observe('record', Observed(Row));
        Observer.Expect('setview|text', 'Invalid expression of type: table view.\WHERE(=CONST())');
        Observer.Expect('setview|code', 'DB:Ok');
        Observer.Expect('record', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2))|Customer No.: C2|1|B');
        Observer.Verify();
    end;
}
