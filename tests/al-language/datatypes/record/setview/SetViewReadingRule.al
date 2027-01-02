// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), table 91249 "REC SetView Kinds Row" (SetViewMalformedFieldKinds.al)
// Area: how SetView reads its text: the parts, the list of conditions, the name, the keyword, the value. Each view runs on a Record, a temporary
//   Record, a RecordRef and a RecordRef of a temporary Record, with one expected result for all four: the view, the filters, the
//   number of rows and the first row after the call, or the text of the error. Each has a filter before the call; a raise must keep it.
//   About 40 of the view texts are also in the older SetView files, most of them in SetViewMalformedFieldKinds.al. They stay here for the four receivers.
// Facts:
//   A view is VERSION(..), SORTING(..), ORDER(..) and WHERE(..), in any order. A second SORTING or WHERE raises, and so does another word.
//   WHERE is a list of any length: a name up to =, FILTER, CONST, 1 or 0 up to (, a value, then a comma or the closing parenthesis. Everything else
//   raises "Invalid expression of type: table view.", at every place of the list and for every type of field.
//   A name is a number (alone or after Field), a field name or a caption of the session language. Else it is the start of a
//   field name, and after that the start of a caption; of several the first declared one. timestamp is the first field, and SystemId is called $systemId.
//   A condition on a name of no field is dropped, and so is such a name in SORTING.
//   A caption is the one of the session language, or the English one where the field has none in it. Measured in English, German, French, Danish,
//   Spanish and Dutch sessions; the system fields have captions in each of them.
//   FILTER() is a filter written as == that keeps every row, for every type. The value of CONST is the text itself up to the first ).
// Not here: a field name that is also the caption of another field, a second ORDER or VERSION, SORTING of a FlowField,
//   FilterPageBuilder.SetView and the views of page, report and XMLport properties.
// BC versions: 27.5+

// local object: the tests assert its field names, captions, numbers and their order.
table 92990 "REC SetView Names Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(30; CustomerGroup; Code[20]) { }
        field(29; "Customer No."; Code[20]) { }
        field(3; Zip; Code[20]) { Caption = 'Town'; }
        field(4; "Town Code"; Code[20]) { }
        field(5; Debtor; Code[20]) { CaptionML = ENU = 'Customer Ref', DEU = 'Debitor'; }
        field(6; "Time Zone"; Code[20]) { }
        field(7; Number; Code[20]) { CaptionML = ENU = 'Number', DEU = 'Zahl'; }
        field(8; Vendor; Code[20]) { Caption = 'Supplier'; }
        field(9; Buyer; Code[20]) { CaptionML = ENU = 'Buyer Ref', FRA = 'Acheteur', DAN = 'Indkøber'; }
        field(10; State; Option) { OptionMembers = Open,"Paid?","A*","@x"; }
        field(15; "Abc One"; Code[20]) { }
        field(13; "Abc Two"; Code[20]) { }
        field(14; Xa; Code[20]) { Caption = 'Abd B'; }
        field(12; Xb; Code[20]) { Caption = 'Abd A'; }
        field(11; Xc; Code[20]) { Caption = 'Abe Base'; }
    }

    keys
    {
        key(PK; CustomerGroup) { Clustered = true; }
    }
}

// local object: fields after those of the table, one with a lower number.
tableextension 92991 "REC SetView Names Row Ext" extends "REC SetView Names Row"
{
    fields
    {
        field(91252; "Abf Ext"; Code[20]) { }
        field(91251; "Abf Low"; Code[20]) { }
        field(91250; "Abe Ext"; Code[20]) { }
        field(91249; "Abc Ext"; Code[20]) { }
    }
}

codeunit 92992 "REC SetView Rule Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        SessionLanguage: Integer;
        LanguageBefore: Integer;

    local procedure Initialize()
    var
        KindsRow: Record "REC SetView Kinds Row";
        NamesRow: Record "REC SetView Names Row";
    begin
        KindsRow.DeleteAll();
        NamesRow.DeleteAll();
        Clear(Observer);
        SessionLanguage := 0;
        LanguageBefore := GlobalLanguage();
    end;

    // The one expected result of `View` on the four receivers of a table with a field of every type.
    local procedure CheckKinds(View: Text; Expected: Text)
    var
        Row: Record "REC SetView Kinds Row";
        TempRow: Record "REC SetView Kinds Row" temporary;
        Ref: RecordRef;
    begin
        SeedKinds(Row);
        SeedKinds(TempRow);
        Commit();
        asserterror SetKindsView(Row, View);
        Check('Record', View, Raised(View) + ShownKinds(Row), Expected);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(Customer No.=FILTER(C2))');
        asserterror SetRefView(Ref, View);
        Check('RecordRef', View, Raised(View) + ShownRef(Ref), Expected);
        asserterror SetKindsView(TempRow, View);
        Check('temporary Record', View, Raised(View) + ShownKinds(TempRow), Expected);
        Clear(Ref);
        Ref.GetTable(TempRow);
        Ref.SetView('WHERE(Customer No.=FILTER(C2))');
        asserterror SetRefView(Ref, View);
        Check('temporary RecordRef', View, Raised(View) + ShownRef(Ref), Expected);
    end;

    // The same on a table with names and captions that start alike.
    local procedure CheckNames(View: Text; Expected: Text)
    var
        Row: Record "REC SetView Names Row";
        TempRow: Record "REC SetView Names Row" temporary;
        Ref: RecordRef;
    begin
        SeedNames(Row);
        SeedNames(TempRow);
        Commit();
        asserterror SetNamesView(Row, View);
        Check('Record', View, Raised(View) + ShownNames(Row), Expected);
        Ref.GetTable(Row);
        Ref.SetView('WHERE(CustomerGroup=FILTER(2))');
        asserterror SetRefView(Ref, View);
        Check('RecordRef', View, Raised(View) + ShownRef(Ref), Expected);
        asserterror SetNamesView(TempRow, View);
        Check('temporary Record', View, Raised(View) + ShownNames(TempRow), Expected);
        Clear(Ref);
        Ref.GetTable(TempRow);
        Ref.SetView('WHERE(CustomerGroup=FILTER(2))');
        asserterror SetRefView(Ref, View);
        Check('temporary RecordRef', View, Raised(View) + ShownRef(Ref), Expected);
    end;

    local procedure Check(Receiver: Text; View: Text; Actual: Text; Expected: Text)
    begin
        Observer.Observe(Receiver + ' ' + View, Actual);
        Observer.Expect(Receiver + ' ' + View, Expected);
    end;

    // The three calls set the language of the test and end with an error of their own, so that a call that raises and one that does not are read alike.
    local procedure SetKindsView(var Row: Record "REC SetView Kinds Row"; View: Text)
    begin
        if SessionLanguage <> 0 then
            GlobalLanguage(SessionLanguage);
        Row.SetView(View);
        Error('no error');
    end;

    local procedure SetNamesView(var Row: Record "REC SetView Names Row"; View: Text)
    begin
        if SessionLanguage <> 0 then
            GlobalLanguage(SessionLanguage);
        Row.SetView(View);
        Error('no error');
    end;

    local procedure SetRefView(var Ref: RecordRef; View: Text)
    begin
        if SessionLanguage <> 0 then
            GlobalLanguage(SessionLanguage);
        Ref.SetView(View);
        Error('no error');
    end;

    // The error, with <view> for the text of the view, or nothing where SetView did not raise.
    local procedure Raised(View: Text) Result: Text
    begin
        GlobalLanguage(LanguageBefore);
        if GetLastErrorText() = 'no error' then
            exit('');
        exit(GetLastErrorCode() + ': ' + GetLastErrorText().Replace(View, '<view>') + ' | ');
    end;

    local procedure ShownKinds(var Row: Record "REC SetView Kinds Row") Result: Text
    begin
        Result := Row.GetView() + ' | ' + Row.GetFilters() + ' | ' + Format(Row.Count());
        if Row.FindFirst() then
            Result += Row.Code;
    end;

    local procedure ShownNames(var Row: Record "REC SetView Names Row") Result: Text
    begin
        Result := Row.GetView() + ' | ' + Row.GetFilters() + ' | ' + Format(Row.Count());
        if Row.FindFirst() then
            Result += Row.CustomerGroup;
    end;

    local procedure ShownRef(var Ref: RecordRef) Result: Text
    begin
        Result := Ref.GetView() + ' | ' + Ref.GetFilters() + ' | ' + Format(Ref.Count());
        if Ref.FindFirst() then
            Result += Format(Ref.FieldIndex(1).Value());
    end;

    local procedure SeedKinds(var Row: Record "REC SetView Kinds Row")
    begin
        Row.Reset();
        Row.DeleteAll();
        AddKinds(Row, 'A', 'C1', 1, 'N');
        AddKinds(Row, 'B', 'C2', 2, 'S');
        AddKinds(Row, 'C', 'C1', 0, 'N');
        AddKinds(Row, 'D', 'C1', 4, 'S');
        Row.SetRange("Customer No.", 'C2');
    end;

    local procedure AddKinds(var Row: Record "REC SetView Kinds Row"; NewCode: Code[20]; CustomerNo: Code[20]; Amount: Integer; Region: Code[10])
    begin
        Row.Init();
        Row.Code := NewCode;
        Row."Customer No." := CustomerNo;
        Row.Amount := Amount;
        Row.Region := Region;
        Row."Ext Value" := CustomerNo;
        Row.Insert();
    end;

    local procedure SeedNames(var Row: Record "REC SetView Names Row")
    begin
        Row.Reset();
        Row.DeleteAll();
        Row.Init();
        Row.CustomerGroup := '1';
        Row.Zip := '8';
        Row.Insert();
        Row.CustomerGroup := '2';
        Row."Customer No." := '1';
        Row.Insert();
        Row.CustomerGroup := '3';
        Row."Customer No." := '';
        Row.Debtor := '1';
        Row.Insert();
        Row.SetRange(CustomerGroup, '2');
    end;

    [Test]
    procedure SetView_NoOperator_EveryFieldType_Raises()
    // CLAIM: a condition that is a field name alone raises, for a field of every type and class.
    begin
        Initialize();
        CheckKinds('WHERE(Code)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Amount)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Unit Cost (LCY))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Status)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Posted On)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Open)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Name)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Qty)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Row Filter)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Ext Value)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NoValue_EveryFieldType_Raises()
    // CLAIM: a condition that ends after = raises.
    begin
        Initialize();
        CheckKinds('WHERE(Code=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Amount=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Unit Cost (LCY)=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Status=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Posted On=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Open=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Name=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Qty=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Row Filter=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Ext Value=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValueWithoutKeyword_EveryFieldType_Raises()
    // CLAIM: a value without FILTER or CONST raises.
    begin
        Initialize();
        CheckKinds('WHERE(Code=A)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=C1)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Amount=1)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=N)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Unit Cost (LCY)=0)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Status=Open)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Posted On=01/01/26)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Open=Yes)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Name=X)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Qty=3)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Row Filter=Z)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Ext Value=C1)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_KeywordFilters_EveryFieldType_Raises()
    // CLAIM: the keyword FILTERS raises, with and without a value.
    begin
        Initialize();
        CheckKinds('WHERE(Code=FILTERS(A))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTERS(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Amount=FILTERS(1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=FILTERS(N))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Unit Cost (LCY)=FILTERS(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Status=FILTERS(Open))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Posted On=FILTERS(01/01/26))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Open=FILTERS(Yes))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Name=FILTERS(X))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Qty=FILTERS(3))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Row Filter=FILTERS(Z))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Ext Value=FILTERS(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Unit Cost (LCY)=FILTERS())', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Posted On=FILTERS())', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_KeywordNfilter_EveryFieldType_Raises()
    // CLAIM: the keyword NFILTER raises.
    begin
        Initialize();
        CheckKinds('WHERE(Code=NFILTER(A))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=NFILTER(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Amount=NFILTER(1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=NFILTER(N))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Unit Cost (LCY)=NFILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Status=NFILTER(Open))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Posted On=NFILTER(01/01/26))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Open=NFILTER(Yes))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Name=NFILTER(X))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Qty=NFILTER(3))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Row Filter=NFILTER(Z))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Ext Value=NFILTER(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_PartWheres_EveryFieldType_Raises()
    // CLAIM: the part WHERES raises.
    begin
        Initialize();
        CheckKinds('WHERES(Code=FILTER(A))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Customer No.=FILTER(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Amount=FILTER(1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Region=FILTER(N))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Status=FILTER(Open))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Posted On=FILTER(01/01/26))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Open=FILTER(Yes))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Name=FILTER(X))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Qty=FILTER(3))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Row Filter=FILTER(Z))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERES(Ext Value=FILTER(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_PartSortin_EveryFieldType_Raises()
    // CLAIM: the part SORTIN raises.
    begin
        Initialize();
        CheckKinds('SORTIN(Code) WHERE(Code=FILTER(A))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Customer No.) WHERE(Customer No.=FILTER(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Amount) WHERE(Amount=FILTER(1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Region) WHERE(Region=FILTER(N))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Unit Cost (LCY)) WHERE(Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Status) WHERE(Status=FILTER(Open))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Posted On) WHERE(Posted On=FILTER(01/01/26))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Open) WHERE(Open=FILTER(Yes))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Name) WHERE(Name=FILTER(X))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Qty) WHERE(Qty=FILTER(3))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Row Filter) WHERE(Row Filter=FILTER(Z))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTIN(Ext Value) WHERE(Ext Value=FILTER(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CloseParenthesisBeforeWhere_EveryFieldType_Raises()
    // CLAIM: a ) before WHERE raises.
    begin
        Initialize();
        CheckKinds(')WHERE(Code=FILTER(A))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Customer No.=FILTER(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Amount=FILTER(1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Region=FILTER(N))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Status=FILTER(Open))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Posted On=FILTER(01/01/26))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Open=FILTER(Yes))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Name=FILTER(X))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Qty=FILTER(3))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Row Filter=FILTER(Z))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds(')WHERE(Ext Value=FILTER(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_WhereWithoutParenthesis_EveryFieldType_Raises()
    // CLAIM: WHERE without its ( raises.
    begin
        Initialize();
        CheckKinds('WHERE Code=FILTER(A)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Customer No.=FILTER(C1)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Amount=FILTER(1)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Region=FILTER(N)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Unit Cost (LCY)=FILTER(0)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Status=FILTER(Open)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Posted On=FILTER(01/01/26)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Open=FILTER(Yes)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Name=FILTER(X)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Qty=FILTER(3)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Row Filter=FILTER(Z)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE Ext Value=FILTER(C1)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyWhereAfterSorting_EveryStoredFieldType_Raises()
    // CLAIM: an empty WHERE after SORTING of a field raises.
    begin
        Initialize();
        CheckKinds('SORTING(Code) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Customer No.) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Amount) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Region) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Unit Cost (LCY)) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Status) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Posted On) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Open) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Name) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Qty) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Row Filter) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Ext Value) WHERE()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_EmptyFilter_EveryFieldType_KeepsEveryRow()
    // CLAIM: FILTER() sets a filter that GetView writes as == and that keeps every row.
    begin
        Initialize();
        CheckKinds('WHERE(Code=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(==)) | Code: == | 4A');
        CheckKinds('WHERE(Customer No.=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(==)) | Customer No.: == | 4A');
        CheckKinds('WHERE(Amount=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Amount=FILTER(==)) | Amount: == | 4A');
        CheckKinds('WHERE(Region=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(==)) | Area: == | 4A');
        CheckKinds('WHERE(Unit Cost (LCY)=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(==)) | Unit Cost (LCY): == | 4A');
        CheckKinds('WHERE(Status=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Status=FILTER(==)) | Status: == | 4A');
        CheckKinds('WHERE(Posted On=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Posted On=FILTER(==)) | Posted On: == | 4A');
        CheckKinds('WHERE(Open=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Open=FILTER(==)) | Open: == | 4A');
        CheckKinds('WHERE(Name=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(==)) | Name: == | 4A');
        CheckKinds('WHERE(Qty=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Qty=FILTER(==)) | Qty: == | 4A');
        CheckKinds('WHERE(Row Filter=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Row Filter=FILTER(==)) | Row Filter: == | 4A');
        CheckKinds('WHERE(Ext Value=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(==)) | Ext Value: == | 4A');
        CheckKinds('WHERE($systemId=FILTER())', 'VERSION(1) SORTING(Code) WHERE(System ID=FILTER(==)) | System ID: == | 4A');
        CheckKinds('WHERE(SystemCreatedAt=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Created At=FILTER(==)) | Created At: == | 4A');
        CheckKinds('WHERE(Customer No.=1())', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(==)) | Customer No.: == | 4A');
        CheckKinds('WHERE(Status=FILTER( ))', 'VERSION(1) SORTING(Code) WHERE(Status=FILTER(==)) | Status: == | 4A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_TwoConditionsOnOneField_LastOneCounts()
    // CLAIM: of two conditions on one field the last one counts, also where one is FILTER().
    begin
        Initialize();
        CheckKinds('WHERE(Code=FILTER(),Code=FILTER(A))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A)) | Code: A | 1A');
        CheckKinds('WHERE(Code=FILTER(A),Code=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(==)) | Code: == | 4A');
        CheckKinds('WHERE(Open=FILTER(Yes),Open=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Open=FILTER(==)) | Open: == | 4A');
        CheckKinds('WHERE(Cust=FILTER(C2),Customer No.=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_UnknownName_BesideEveryFieldType_IsDropped()
    // CLAIM: a condition on a name of no field is dropped and the other one applies.
    begin
        Initialize();
        CheckKinds('WHERE(NoSuch=FILTER(X),Code=FILTER(A))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A)) | Code: A | 1A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Customer No.=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Amount=FILTER(1))', 'VERSION(1) SORTING(Code) WHERE(Amount=FILTER(1)) | Amount: 1 | 1A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Region=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | 2A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Unit Cost (LCY)=FILTER(0))', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(0)) | Unit Cost (LCY): 0 | 4A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Status=FILTER(Open))', 'VERSION(1) SORTING(Code) WHERE(Status=FILTER(Open)) | Status: Open | 4A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Posted On=FILTER(01/01/26))', 'VERSION(1) SORTING(Code) WHERE(Posted On=FILTER(2026-01-01)) | Posted On: 01/01/26 | 0');
        CheckKinds('WHERE(NoSuch=FILTER(X),Open=FILTER(Yes))', 'VERSION(1) SORTING(Code) WHERE(Open=FILTER(true)) | Open: Yes | 0');
        CheckKinds('WHERE(NoSuch=FILTER(X),Name=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(X)) | Name: X | 0');
        CheckKinds('WHERE(NoSuch=FILTER(X),Qty=FILTER(3))', 'VERSION(1) SORTING(Code) WHERE(Qty=FILTER(3)) | Qty: 3 | 3A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Row Filter=FILTER(Z))', 'VERSION(1) SORTING(Code) WHERE(Row Filter=FILTER(Z)) | Row Filter: Z | 4A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Ext Value=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(C1)) | Ext Value: C1 | 3A');
        CheckKinds('WHERE(Code=FILTER(A),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A)) | Code: A | 1A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE(Amount=FILTER(1),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Amount=FILTER(1)) | Amount: 1 | 1A');
        CheckKinds('WHERE(Region=FILTER(N),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | 2A');
        CheckKinds('WHERE(Unit Cost (LCY)=FILTER(0),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Unit Cost (LCY)=FILTER(0)) | Unit Cost (LCY): 0 | 4A');
        CheckKinds('WHERE(Status=FILTER(Open),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Status=FILTER(Open)) | Status: Open | 4A');
        CheckKinds('WHERE(Posted On=FILTER(01/01/26),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Posted On=FILTER(2026-01-01)) | Posted On: 01/01/26 | 0');
        CheckKinds('WHERE(Open=FILTER(Yes),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Open=FILTER(true)) | Open: Yes | 0');
        CheckKinds('WHERE(Name=FILTER(X),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(X)) | Name: X | 0');
        CheckKinds('WHERE(Qty=FILTER(3),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Qty=FILTER(3)) | Qty: 3 | 3A');
        CheckKinds('WHERE(Row Filter=FILTER(Z),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Row Filter=FILTER(Z)) | Row Filter: Z | 4A');
        CheckKinds('WHERE(Ext Value=FILTER(C1),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(C1)) | Ext Value: C1 | 3A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ListOfConditions_AnyLength_ReadsEach()
    // CLAIM: a WHERE of two, five and ten conditions, also with CONST first and last.
    begin
        Initialize();
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1)) | Code: A|B|C, Customer No.: C1 | 2A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),Area=FILTER(N),Unit Cost (LCY)=FILTER(0)) | Code: A|B|C, Customer No.: C1, Amount: >0, Area: N, Unit Cost (LCY): 0 | 1A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=FILTER(0),Status=CONST(Open),Open=CONST(No),Posted On=FILTER(),$systemId=FILTER(),Name=FILTER(<>X))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),Area=FILTER(N),Unit Cost (LCY)=FILTER(0),Status=FILTER(Open),Posted On=FILTER(==),Open=FILTER(false),Name=FILTER(<>X),System ID=FILTER(==)) | Code: A|B|C, Customer No.: C1, Amount: >0, Area: N, Unit Cost (LCY): 0, Status: Open, Posted On: ==, Open: No, Name: <>X, System ID: == | 1A');
        CheckKinds('WHERE(Customer No.=CONST(C1),Code=FILTER(A|B|C))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1)) | Code: A|B|C, Customer No.: C1 | 2A');
        CheckKinds('WHERE(Customer No.=CONST(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=CONST(0))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),Area=FILTER(N),Unit Cost (LCY)=FILTER(0)) | Code: A|B|C, Customer No.: C1, Amount: >0, Area: N, Unit Cost (LCY): 0 | 1A');
        CheckKinds('WHERE(Customer No.=CONST(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=FILTER(0),Status=CONST(Open),Open=CONST(No),Posted On=FILTER(),$systemId=FILTER(),Name=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),Area=FILTER(N),Unit Cost (LCY)=FILTER(0),Status=FILTER(Open),Posted On=FILTER(==),Open=FILTER(false),Name=FILTER(X),System ID=FILTER(==)) | Code: A|B|C, Customer No.: C1, Amount: >0, Area: N, Unit Cost (LCY): 0, Status: Open, Posted On: ==, Open: No, Name: X, System ID: == | 0');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ListOfConditions_UnknownNames_AreDropped()
    // CLAIM: names of no field are dropped at every place of a list of two, five and ten.
    begin
        Initialize();
        CheckKinds('WHERE(NoSuch=CONST(X),Code=FILTER(A|B|C))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C)) | Code: A|B|C | 3A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0),Area=FILTER(N),Unit Cost (LCY)=FILTER(0)) | Code: A|B|C, Amount: >0, Area: N, Unit Cost (LCY): 0 | 1A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),NoSuch=FILTER(X),Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1),Amount=FILTER(>0),Area=FILTER(N),Unit Cost (LCY)=FILTER(0)) | Customer No.: C1, Amount: >0, Area: N, Unit Cost (LCY): 0 | 1A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),NoSuch=FILTER(X),Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Area=FILTER(N),Unit Cost (LCY)=FILTER(0)) | Code: A|B|C, Customer No.: C1, Area: N, Unit Cost (LCY): 0 | 2A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),NoSuch=FILTER(X),Unit Cost (LCY)=FILTER(0))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),Unit Cost (LCY)=FILTER(0)) | Code: A|B|C, Customer No.: C1, Amount: >0, Unit Cost (LCY): 0 | 1A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),Area=FILTER(N)) | Code: A|B|C, Customer No.: C1, Amount: >0, Area: N | 1A');
        CheckKinds('WHERE(NoSuch=CONST(X),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Field99=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0),Area=FILTER(N)) | Code: A|B|C, Amount: >0, Area: N | 1A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Code=FILTER(A|B|C),Amount=FILTER(>0),Field99=FILTER(),Unit Cost (LCY)=FILTER(0),Status=CONST(Open),Open=CONST(No),Posted On=FILTER(),$systemId=FILTER(),No Such=CONST(1))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Amount=FILTER(>0),Unit Cost (LCY)=FILTER(0),Status=FILTER(Open),Posted On=FILTER(==),Open=FILTER(false),System ID=FILTER(==)) | Code: A|B|C, Amount: >0, Unit Cost (LCY): 0, Status: Open, Posted On: ==, Open: No, System ID: == | 2A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),NoSuch=FILTER(X),(NoSuch=FILTER(X),NoSuch)x=FILTER(X),Posted On=FILTER(),$systemId=FILTER(),Name=FILTER(<>X))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),Area=FILTER(N),Posted On=FILTER(==),Name=FILTER(<>X),System ID=FILTER(==)) | Code: A|B|C, Customer No.: C1, Amount: >0, Area: N, Posted On: ==, Name: <>X, System ID: == | 1A');
        CheckKinds('WHERE(NoSuch=FILTER(X),NoSuch=FILTER(X),NoSuch=FILTER(X),NoSuch=FILTER(X),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) |  | 4A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ListOfTwo_BadCondition_Raises()
    // CLAIM: one bad condition in a list of two raises, in both places.
    begin
        Initialize();
        CheckKinds('WHERE(=FILTER(X),Code=FILTER(A|B|C))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),=FILTER(X))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=N,Code=FILTER(A|B|C))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Region=N)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Region)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=,Code=FILTER(A|B|C))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Region=)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=FILTERS(N),Code=FILTER(A|B|C))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Region=FILTERS(N))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=NFILTER(N),Code=FILTER(A|B|C))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Region=NFILTER(N))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(NoSuch=X,Code=FILTER(A|B|C))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),NoSuch=X)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ListOfFive_BadCondition_Raises()
    // CLAIM: one bad condition in a list of five raises, at every place.
    begin
        Initialize();
        CheckKinds('WHERE(=FILTER(X),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),=FILTER(X),Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),=FILTER(X),Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),=FILTER(X),Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),=FILTER(X))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=N,Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Region=N,Amount=FILTER(>0),Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Region=N,Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=N,Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Region=N)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),Region=FILTER(N),Region)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Status=Open,Region=FILTER(N),Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),NoSuch=FILTER(X),Price=1,Unit Cost (LCY)=FILTER(0))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Customer No.=FILTER(C1) Code=FILTER(A),Amount=FILTER(1),Region=FILTER(N),Open=FILTER(No))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CommaBeforeCondition_IsPartOfTheName()
    // CLAIM: a name goes on to the next =, commas included, and then names no field.
    begin
        Initialize();
        CheckKinds('WHERE(Region,Code=FILTER(A|B|C))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),,Region=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE(Customer No.=FILTER(C1),Code=FILTER(A|B|C),Amount=FILTER(>0),,Region=FILTER(N),Open=FILTER(No))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A|B|C),Customer No.=FILTER(C1),Amount=FILTER(>0),Open=FILTER(false)) | Code: A|B|C, Customer No.: C1, Amount: >0, Open: No | 1A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SyntaxError_ComesBeforeAValueTheTypeCannotRead()
    // CLAIM: a syntax error comes before a value the field type cannot read, in both orders.
    begin
        Initialize();
        CheckKinds('WHERE(Amount=FILTER(abc),Region=N)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Status=CONST(abc),Region=N)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Region=N,Amount=FILTER(abc))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ValueTheTypeCannotRead_Raises()
    // CLAIM: a value the field type cannot read raises the error of the type, beside a readable condition.
    begin
        Initialize();
        CheckKinds('WHERE(Amount=FILTER(abc),Region=FILTER(N))', 'InvalidFilterExpression:Evaluate: The value "abc" can''t be evaluated into type Integer. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(NoSuch=FILTER(X),Amount=FILTER(abc))', 'InvalidFilterExpression:Evaluate: The value "abc" can''t be evaluated into type Integer. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ExtensionField_BesideOtherFieldClasses_ComesFirstInGetView()
    // CLAIM: GetView writes the condition on a field of an extension before the ones on a FlowField, a FlowFilter and a system field.
    begin
        Initialize();
        CheckKinds('WHERE(Row Filter=FILTER(Z),Ext Value=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(C1),Row Filter=FILTER(Z)) | Ext Value: C1, Row Filter: Z | 3A');
        CheckKinds('WHERE(Qty=FILTER(3),Ext Value=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(C1),Qty=FILTER(3)) | Ext Value: C1, Qty: 3 | 3A');
        CheckKinds('WHERE(Ext Value=FILTER(C1),Row Filter=FILTER(Z),Qty=FILTER(3))', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(C1),Row Filter=FILTER(Z),Qty=FILTER(3)) | Ext Value: C1, Row Filter: Z, Qty: 3 | 3A');
        CheckKinds('WHERE($systemId=FILTER(),Ext Value=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(C1),System ID=FILTER(==)) | Ext Value: C1, System ID: == | 3A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NumberOrQuotedName_NamesTheField()
    // CLAIM: a field is named by its number alone, by Field and a number, by a name in quotes and by $systemId.
    begin
        Initialize();
        CheckKinds('WHERE(1=FILTER(1))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(1)) | Code: 1 | 0');
        CheckKinds('WHERE(1=FILTER(A))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A)) | Code: A | 1A');
        CheckKinds('WHERE(02=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE(Field 2=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE(Field02=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE(Field+2=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE("Customer No."=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE("Cust"=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        CheckKinds('WHERE($SYSTEMID=FILTER())', 'VERSION(1) SORTING(Code) WHERE(System ID=FILTER(==)) | System ID: == | 4A');
        CheckKinds('WHERE($sys=FILTER())', 'VERSION(1) SORTING(Code) WHERE(System ID=FILTER(==)) | System ID: == | 4A');
        CheckKinds('WHERE(2=FILTER(C1),Amount=FILTER(>0))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1),Amount=FILTER(>0)) | Customer No.: C1, Amount: >0 | 2A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_OtherSpelling_NamesNoField()
    // CLAIM: $ and the name of another system field, a number with a sign or a dot, brackets and one quote at the end name no field.
    begin
        Initialize();
        CheckKinds('WHERE($systemCreatedAt=FILTER())', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE($systemModifiedBy=FILTER())', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(-2=FILTER(1))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(2.=FILTER(1))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(Field-2=FILTER(1))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(Field2x=FILTER(1))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(Field=FILTER(1))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE([Code]=FILTER(A))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(Customer No."=FILTER(C1))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(Customer  No.=FILTER(C1))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE([Code]=FILTER(B),Customer No.=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SystemIdWithoutDollar_NamesNoField()
    // CLAIM: SystemId without the $ names no field.
    begin
        Initialize();
        CheckKinds('WHERE(SystemId=FILTER())', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(SystemId=FILTER(),Customer No.=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | 3A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_QuotedNameWithoutEnd_Raises()
    // CLAIM: a name that starts with a quote and has no second one raises.
    begin
        Initialize();
        CheckKinds('WHERE("Customer No.=FILTER(C1))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE("NoSuch=FILTER(X))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING("Customer No.)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Parts_RepeatedOrBad_Raise()
    // CLAIM: a second WHERE or SORTING, a VERSION that is no number, an empty ORDER and an empty name in SORTING raise.
    begin
        Initialize();
        CheckKinds('WHERE(Code=FILTER(A)) WHERE(Region=FILTER(N))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Region) SORTING(Code)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('VERSION() WHERE(Code=FILTER(A))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('VERSION(x)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('ORDER()', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING( )', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(,)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Code,)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(,Code)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Code', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Code)x', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Code=FILTER(A)) x', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Code=FILTER(A)),', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Parts_AnyOrder_AreRead()
    // CLAIM: the parts are read in any order, with and without a blank between them.
    begin
        Initialize();
        CheckKinds('WHERE(Code=FILTER(A|B)) SORTING(Region)', 'VERSION(1) SORTING(Area) WHERE(Code=FILTER(A|B)) | Code: A|B | 2A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Region=FILTER(N)) VERSION(2) SORTING(Region)', 'VERSION(1) SORTING(Area) WHERE(Area=FILTER(N)) | Area: N | 2A');
        CheckKinds('SORTING(Region)ORDER(Descending)WHERE(NoSuch=FILTER(X),Region=FILTER(N))', 'VERSION(1) SORTING(Area) ORDER(Descending) WHERE(Area=FILTER(N)) | Area: N | 2C');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Sorting_UnknownNames_AreDropped()
    // CLAIM: SORTING drops the names of no field and reads the start of a name, as WHERE does.
    begin
        Initialize();
        CheckKinds('SORTING(NoSuch,Region)', 'VERSION(1) SORTING(Area) |  | 4A');
        CheckKinds('SORTING(Region,NoSuch)', 'VERSION(1) SORTING(Area) |  | 4A');
        CheckKinds('SORTING(NoSuch,Region,Customer No.) ORDER(Descending)', 'VERSION(1) SORTING(Area,Customer No.) ORDER(Descending) |  | 4B');
        CheckKinds('SORTING(Cust)', 'VERSION(1) SORTING(Customer No.) |  | 4A');
        CheckKinds('SORTING(2)', 'VERSION(1) SORTING(Customer No.) |  | 4A');
        CheckKinds('SORTING(Are,Cust)', 'VERSION(1) SORTING(Area,Customer No.) |  | 4A');
        CheckKinds('SORTING(Unit Cost (LCY))', 'VERSION(1) SORTING(Unit Cost (LCY)) |  | 4A');
        CheckKinds('SORTING(NoSuch(x))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('SORTING(NoSuch(x) WHERE(Region=FILTER(N),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | 2A');
        CheckKinds('SORTING(Code)) WHERE(Region=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | 2A');
        CheckKinds('SORTING(Code WHERE(Region=N)', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('SORTING(Reg,Cust) WHERE(NoSuch=FILTER(X),Region=FILTER(N))', 'VERSION(1) SORTING(Area,Customer No.) WHERE(Area=FILTER(N)) | Area: N | 2A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ConstValue_IsTheTextItself()
    // CLAIM: the value of CONST is the text itself, not a filter.
    begin
        Initialize();
        CheckKinds('WHERE(Name=CONST(>0))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(''>0'')) | Name: ''>0'' | 0');
        CheckKinds('WHERE(Name=CONST(1..2))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(''1..2'')) | Name: ''1..2'' | 0');
        CheckKinds('WHERE(Name=CONST(1|2))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(''1|2'')) | Name: ''1|2'' | 0');
        CheckKinds('WHERE(Name=CONST(<>1))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(''<>1'')) | Name: ''<>1'' | 0');
        CheckKinds('WHERE(Name=CONST(a&b))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(''a&b'')) | Name: ''a&b'' | 0');
        CheckKinds('WHERE(Name=CONST(=1))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(''=1'')) | Name: ''=1'' | 0');
        CheckKinds('WHERE(Name=CONST("x"))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(x)) | Name: x | 0');
        CheckKinds('WHERE(Name=CONST(it''s))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(it''s)) | Name: it''s | 0');
        CheckKinds('WHERE(Code=CONST(A|B))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(''A|B'')) | Code: ''A|B'' | 0');
        CheckKinds('WHERE(Ext Value=CONST(>0))', 'VERSION(1) SORTING(Code) WHERE(Ext Value=FILTER(''>0'')) | Ext Value: ''>0'' | 0');
        CheckKinds('WHERE(NoSuch=FILTER(X),Code=CONST(A|B))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(''A|B'')) | Code: ''A|B'' | 0');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ConstValue_WildcardOrQuoteFirst_IsTheTextItself()
    // CLAIM: the value of CONST is the text itself, also with a wildcard or a quote or @ first.
    begin
        Initialize();
        CheckKinds('WHERE(Name=CONST(X*))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(=''X*'')) | Name: =''X*'' | 0');
        CheckKinds('WHERE(Name=CONST(?))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(=''?'')) | Name: =''?'' | 0');
        CheckKinds('WHERE(Name=CONST(@x))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(''@x'')) | Name: ''@x'' | 0');
        CheckKinds('WHERE(Name=CONST(''1''))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(''''''1'''''')) | Name: ''''''1'''''' | 0');
        CheckKinds('WHERE(Name=CONST(''''))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER('''''''''''')) | Name: '''''''''''' | 0');
        CheckKinds('WHERE(Code=CONST(''A''))', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(''''''A'''''')) | Code: ''''''A'''''' | 0');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ConstValue_OtherTypes_RaiseForAFilter()
    // CLAIM: a filter as the value of CONST raises on a field of another type.
    begin
        Initialize();
        CheckKinds('WHERE(Amount=CONST(>0))', 'Evaluate: The value ">0" can''t be evaluated into type Integer. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Amount=CONST(1..2))', 'Evaluate: The value "1..2" can''t be evaluated into type Integer. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Status=CONST(<>1))', 'InvalidOptionString: ''<>1'' is not an option. The existing options are: Open,Released | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Open=CONST(1|2))', 'Evaluate: The value "1|2" can''t be evaluated into type Boolean. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Amount=CONST())', 'Evaluate: The value "" can''t be evaluated into type Integer. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Status=CONST())', 'InvalidOptionString: '''' is not an option. The existing options are: Open,Released | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ConstValue_EndsAtTheFirstParenthesis()
    // CLAIM: the value of CONST ends at the first ), or at the second double quote.
    begin
        Initialize();
        CheckKinds('WHERE(NoSuch=CONST(a(b),Region=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | 2A');
        CheckKinds('WHERE(Name=CONST(a(b),Region=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N),Name=FILTER(''a(b'')) | Area: N, Name: ''a(b'' | 0');
        CheckKinds('WHERE(Name=CONST("a)b"),Region=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N),Name=FILTER(''a)b'')) | Area: N, Name: ''a)b'' | 0');
        CheckKinds('WHERE(Name=CONST(a(b)c))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Name=CONST(''a)b''))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Name=CONST("a))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FilterValue_EndsAtItsParenthesis()
    // CLAIM: the value of FILTER ends at its own ); what stands between two single quotes does not count.
    begin
        Initialize();
        CheckKinds('WHERE(Name=FILTER(''a)b''))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(''a)b'')) | Name: ''a)b'' | 0');
        CheckKinds('WHERE(Name=FILTER(''a(b''),Region=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N),Name=FILTER(''a(b'')) | Area: N, Name: ''a(b'' | 0');
        CheckKinds('WHERE(Name=FILTER(''a,b''),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(a,b)) | Name: a,b | 0');
        CheckKinds('WHERE(NoSuch=FILTER(a(b)c),Region=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | 2A');
        CheckKinds('WHERE(Name=FILTER(''a)b))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Name=FILTER(a(b))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(NoSuch=FILTER("a)b"))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Name=FILTER(it''s),Region=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N),Name=FILTER(it''s)) | Area: N, Name: it''s | 0');
        CheckKinds('WHERE(NoSuch=FILTER(it''s),Code=FILTER(it''s))', 'VERSION(1) SORTING(Code) |  | 4A');
        CheckKinds('WHERE(Name=FILTER(''))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FilterEqualsAlone_Raises()
    // CLAIM: FILTER(=) raises.
    begin
        Initialize();
        CheckKinds('WHERE(Code=FILTER(=))', 'InvalidFilterExpression: A value is expected after the ''=''. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(NoSuch=FILTER(X),Code=FILTER(=))', 'InvalidFilterExpression: A value is expected after the ''=''. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Amount=FILTER(=))', 'InvalidFilterExpression: A value is expected after the ''=''. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Sorting_FlowFilter_Raises()
    // CLAIM: SORTING of a FlowFilter raises and leaves the record as it was.
    begin
        Initialize();
        CheckKinds('SORTING(Row Filter)', 'DB:Ok: Sorting cannot be done based on the Row Filter field(s) in the REC SetView Kinds Row table. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Region,Row)', 'DB:Ok: Sorting cannot be done based on the Row Filter field(s) in the REC SetView Kinds Row table. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_StartOfAName_IsTheFirstDeclaredField()
    // CLAIM: the start of a name names the first field whose name starts so, in the order of the declaration, not of the numbers; the table comes before its extension.
    begin
        Initialize();
        CheckNames('WHERE(Customer=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1)) | CustomerGroup: 1 | 11');
        CheckNames('WHERE(Customer=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1),Town=FILTER(8)) | CustomerGroup: 1, Town: 8 | 11');
        CheckNames('SORTING(Customer)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Cust=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1)) | CustomerGroup: 1 | 11');
        CheckNames('WHERE(Cust=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1),Town=FILTER(8)) | CustomerGroup: 1, Town: 8 | 11');
        CheckNames('SORTING(Cust)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(customer=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1)) | CustomerGroup: 1 | 11');
        CheckNames('WHERE(customer=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1),Town=FILTER(8)) | CustomerGroup: 1, Town: 8 | 11');
        CheckNames('SORTING(customer)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Customer N=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer No.=FILTER(1)) | Customer No.: 1 | 12');
        CheckNames('WHERE(Customer N=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer No.=FILTER(1),Town=FILTER(8)) | Customer No.: 1, Town: 8 | 12');
        CheckNames('SORTING(Customer N)', 'VERSION(1) SORTING(Customer No.) |  | 31');
        CheckNames('WHERE(Abc=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Abc One=FILTER(1)) | Abc One: 1 | 0');
        CheckNames('WHERE(Abc=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Abc One=FILTER(1)) | Town: 8, Abc One: 1 | 0');
        CheckNames('SORTING(Abc)', 'VERSION(1) SORTING(Abc One) |  | 31');
        CheckNames('WHERE(Abc T=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Abc Two=FILTER(1)) | Abc Two: 1 | 0');
        CheckNames('WHERE(Abc T=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Abc Two=FILTER(1)) | Town: 8, Abc Two: 1 | 0');
        CheckNames('SORTING(Abc T)', 'VERSION(1) SORTING(Abc Two) |  | 31');
        CheckNames('WHERE(Abf=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Abf Ext=FILTER(1)) | Abf Ext: 1 | 0');
        CheckNames('WHERE(Abf=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Abf Ext=FILTER(1)) | Town: 8, Abf Ext: 1 | 0');
        CheckNames('SORTING(Abf)', 'VERSION(1) SORTING(Abf Ext) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_StartOfAName_ComesBeforeTheStartOfACaption()
    // CLAIM: a caption counts before the start of a name, the start of a name before the start of a caption.
    begin
        Initialize();
        CheckNames('WHERE(Town=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(1)) | Town: 1 | 0');
        CheckNames('WHERE(Town=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Town)', 'VERSION(1) SORTING(Town) |  | 31');
        CheckNames('WHERE(To=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town Code=FILTER(1)) | Town Code: 1 | 0');
        CheckNames('WHERE(To=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Town Code=FILTER(1)) | Town: 8, Town Code: 1 | 0');
        CheckNames('SORTING(To)', 'VERSION(1) SORTING(Town Code) |  | 31');
        CheckNames('WHERE(Zi=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(1)) | Town: 1 | 0');
        CheckNames('WHERE(Zi=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Zi)', 'VERSION(1) SORTING(Town) |  | 31');
        CheckNames('WHERE(Abe=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Abe Ext=FILTER(1)) | Abe Ext: 1 | 0');
        CheckNames('WHERE(Abe=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Abe Ext=FILTER(1)) | Town: 8, Abe Ext: 1 | 0');
        CheckNames('SORTING(Abe)', 'VERSION(1) SORTING(Abe Ext) |  | 31');
        CheckNames('WHERE(Abd=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Abd B=FILTER(1)) | Abd B: 1 | 0');
        CheckNames('WHERE(Abd=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Abd B=FILTER(1)) | Town: 8, Abd B: 1 | 0');
        CheckNames('SORTING(Abd)', 'VERSION(1) SORTING(Abd B) |  | 31');
        CheckNames('WHERE(Customer R=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Customer R=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Customer R)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        CheckNames('WHERE(Customer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Customer Ref=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Customer Ref)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_StartOfASystemFieldName()
    // CLAIM: the start of a system field name or caption names it.
    begin
        Initialize();
        CheckNames('WHERE(Sys=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(SystemC=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(SystemM=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified At=FILTER(==)) | Modified At: == | 31');
        CheckNames('WHERE(Created=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(M=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified At=FILTER(==)) | Modified At: == | 31');
        CheckNames('WHERE(System ID=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('SORTING(Created)', 'VERSION(1) SORTING(Created At) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Timestamp_IsAField()
    // CLAIM: timestamp is the first field: its start, 0, Field0 and an empty name in quotes name it.
    begin
        Initialize();
        CheckNames('WHERE(T=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(timestamp=FILTER(1)) | timestamp: 1 | 0');
        CheckNames('WHERE(Ti=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(timestamp=FILTER(1)) | timestamp: 1 | 0');
        CheckNames('WHERE(Time=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(timestamp=FILTER(1)) | timestamp: 1 | 0');
        CheckNames('WHERE(TIMESTAMP=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(timestamp=FILTER(1)) | timestamp: 1 | 0');
        CheckNames('WHERE(0=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(timestamp=FILTER(1)) | timestamp: 1 | 0');
        CheckNames('WHERE(Field0=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(timestamp=FILTER(1)) | timestamp: 1 | 0');
        CheckNames('WHERE(""=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(timestamp=FILTER(1)) | timestamp: 1 | 0');
        CheckNames('SORTING(tim)', 'VERSION(1) SORTING(timestamp) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_TranslatedCaption_English()
    // CLAIM: in an English session the English caption names the field and the German one names none.
    begin
        Initialize();
        SessionLanguage := 1033;
        CheckNames('WHERE(Customer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Customer Ref=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Customer Ref)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        CheckNames('WHERE(Debitor=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Debitor=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Debitor)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Debi=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Debi=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Debi)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Zahl=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Zahl=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Zahl)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Number=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Number=FILTER(1)) | Number: 1 | 0');
        CheckNames('WHERE(Number=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Number=FILTER(1)) | Town: 8, Number: 1 | 0');
        CheckNames('SORTING(Number)', 'VERSION(1) SORTING(Number) |  | 31');
        CheckNames('WHERE(Kunde=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Kunde=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Kunde)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CaptionOfATranslationFile_English()
    // CLAIM: in an English session the caption names the field, and the German one of the translation file names none.
    begin
        Initialize();
        SessionLanguage := 1033;
        CheckNames('WHERE(Supplier=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Supplier=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Supplier=FILTER(1)) | Town: 8, Supplier: 1 | 0');
        CheckNames('SORTING(Supplier)', 'VERSION(1) SORTING(Supplier) |  | 31');
        CheckNames('WHERE(Supp=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Supp=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Supplier=FILTER(1)) | Town: 8, Supplier: 1 | 0');
        CheckNames('SORTING(Supp)', 'VERSION(1) SORTING(Supplier) |  | 31');
        CheckNames('WHERE(Lieferant=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Lieferant=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Lieferant)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Lief=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Lief=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Lief)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Vendor=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Vendor=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Supplier=FILTER(1)) | Town: 8, Supplier: 1 | 0');
        CheckNames('SORTING(Vendor)', 'VERSION(1) SORTING(Supplier) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_CaptionOfATranslationFile_German()
    // CLAIM: in a German session the caption of the German translation file names the field, whole or its start, and the source caption names none.
    begin
        Initialize();
        SessionLanguage := 1031;
        CheckNames('WHERE(Supplier=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Supplier=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Supplier)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Supp=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Supp=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Supp)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Lieferant=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Lieferant=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Supplier=FILTER(1)) | Town: 8, Supplier: 1 | 0');
        CheckNames('SORTING(Lieferant)', 'VERSION(1) SORTING(Supplier) |  | 31');
        CheckNames('WHERE(Lief=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Lief=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Supplier=FILTER(1)) | Town: 8, Supplier: 1 | 0');
        CheckNames('SORTING(Lief)', 'VERSION(1) SORTING(Supplier) |  | 31');
        CheckNames('WHERE(Vendor=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Vendor=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Supplier=FILTER(1)) | Town: 8, Supplier: 1 | 0');
        CheckNames('SORTING(Vendor)', 'VERSION(1) SORTING(Supplier) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_TranslatedCaption_German()
    // CLAIM: in a German session the German caption names the field, whole or its start, and the English one names none.
    begin
        Initialize();
        SessionLanguage := 1031;
        CheckNames('WHERE(Customer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Customer Ref=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Customer Ref)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Customer R=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Customer R=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Customer R)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Debitor=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Debitor=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Debitor)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        CheckNames('WHERE(Debi=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Debi=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Debi)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        CheckNames('WHERE(Deb=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Deb=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Deb)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        CheckNames('WHERE(Zahl=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Number=FILTER(1)) | Number: 1 | 0');
        CheckNames('WHERE(Zahl=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Number=FILTER(1)) | Town: 8, Number: 1 | 0');
        CheckNames('SORTING(Zahl)', 'VERSION(1) SORTING(Number) |  | 31');
        CheckNames('WHERE(Za=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Number=FILTER(1)) | Number: 1 | 0');
        CheckNames('WHERE(Za=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Number=FILTER(1)) | Town: 8, Number: 1 | 0');
        CheckNames('SORTING(Za)', 'VERSION(1) SORTING(Number) |  | 31');
        CheckNames('WHERE(Number=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Number=FILTER(1)) | Number: 1 | 0');
        CheckNames('WHERE(Number=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Number=FILTER(1)) | Town: 8, Number: 1 | 0');
        CheckNames('SORTING(Number)', 'VERSION(1) SORTING(Number) |  | 31');
        CheckNames('WHERE(Town=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(1)) | Town: 1 | 0');
        CheckNames('WHERE(Town=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Town)', 'VERSION(1) SORTING(Town) |  | 31');
        CheckNames('WHERE(Kunde=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Kunde=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Kunde)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Customer=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1)) | CustomerGroup: 1 | 11');
        CheckNames('WHERE(Customer=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1),Town=FILTER(8)) | CustomerGroup: 1, Town: 8 | 11');
        CheckNames('SORTING(Customer)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SystemFieldCaption_German()
    // CLAIM: in a German session the German captions of the system fields name them and the English ones name none.
    begin
        Initialize();
        SessionLanguage := 1031;
        CheckNames('WHERE(Erstellt=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(Erstellt am=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(Erstellt v=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created By=FILTER(==)) | Created By: == | 31');
        CheckNames('WHERE(Geändert=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified At=FILTER(==)) | Modified At: == | 31');
        CheckNames('WHERE(Geändert von=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified By=FILTER(==)) | Modified By: == | 31');
        CheckNames('WHERE(System-ID=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('WHERE(System-=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('WHERE(System ID=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Created At=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(M=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Sys=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Malformed_German_RaisesInGerman()
    // CLAIM: in a German session the sentence of the error is German.
    begin
        Initialize();
        SessionLanguage := 1031;
        CheckNames('WHERE(Zip)', 'DB:Ok: Ungültiger Ausdruck folgenden Typs: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('WHERE(Zip=1)', 'DB:Ok: Ungültiger Ausdruck folgenden Typs: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('WHERE()', 'DB:Ok: Ungültiger Ausdruck folgenden Typs: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('SORTING()', 'DB:Ok: Ungültiger Ausdruck folgenden Typs: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('WHERE(Zip=FILTER(8),=FILTER(X))', 'DB:Ok: Ungültiger Ausdruck folgenden Typs: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_TranslatedCaption_French()
    // CLAIM: in a French session the French caption names the field; without one the English caption does, and the captions of other languages name none.
    begin
        Initialize();
        SessionLanguage := 1036;
        CheckNames('WHERE(Acheteur=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Buyer Ref=FILTER(1)) | Buyer Ref: 1 | 0');
        CheckNames('WHERE(Acheteur=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Buyer Ref=FILTER(1)) | Town: 8, Buyer Ref: 1 | 0');
        CheckNames('SORTING(Acheteur)', 'VERSION(1) SORTING(Buyer Ref) |  | 31');
        CheckNames('WHERE(Ach=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Buyer Ref=FILTER(1)) | Buyer Ref: 1 | 0');
        CheckNames('WHERE(Ach=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Buyer Ref=FILTER(1)) | Town: 8, Buyer Ref: 1 | 0');
        CheckNames('SORTING(Ach)', 'VERSION(1) SORTING(Buyer Ref) |  | 31');
        CheckNames('WHERE(Buyer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Buyer Ref=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Buyer Ref)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Debitor=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Debitor=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Debitor)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Customer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Customer Ref=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Customer Ref)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        CheckNames('WHERE(Customer R=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Customer R=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Customer R)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        CheckNames('WHERE(Supplier=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Supplier=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Supplier=FILTER(1)) | Town: 8, Supplier: 1 | 0');
        CheckNames('SORTING(Supplier)', 'VERSION(1) SORTING(Supplier) |  | 31');
        CheckNames('WHERE(Lieferant=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Lieferant=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Lieferant)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Town=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(1)) | Town: 1 | 0');
        CheckNames('WHERE(Town=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Town)', 'VERSION(1) SORTING(Town) |  | 31');
        CheckNames('WHERE(Kunde=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Kunde=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Kunde)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Customer=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1)) | CustomerGroup: 1 | 11');
        CheckNames('WHERE(Customer=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1),Town=FILTER(8)) | CustomerGroup: 1, Town: 8 | 11');
        CheckNames('SORTING(Customer)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Number=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Number=FILTER(1)) | Number: 1 | 0');
        CheckNames('WHERE(Number=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Number=FILTER(1)) | Town: 8, Number: 1 | 0');
        CheckNames('SORTING(Number)', 'VERSION(1) SORTING(Number) |  | 31');
        CheckNames('WHERE(Zahl=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Zahl=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Zahl)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SystemFieldCaption_French()
    // CLAIM: in a French session the French captions of the system fields name them and the English ones name none.
    begin
        Initialize();
        SessionLanguage := 1036;
        CheckNames('WHERE(Créé=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(Créé p=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created By=FILTER(==)) | Created By: == | 31');
        CheckNames('WHERE(Modifié à=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified At=FILTER(==)) | Modified At: == | 31');
        CheckNames('WHERE(Modifié par=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified By=FILTER(==)) | Modified By: == | 31');
        CheckNames('WHERE(ID s=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('WHERE(ID système=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('WHERE(System ID=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Created At=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(M=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified At=FILTER(==)) | Modified At: == | 31');
        CheckNames('WHERE(Sys=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(Erstellt=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Malformed_French_RaisesInFrench()
    // CLAIM: in a French session the sentence of the error is French.
    begin
        Initialize();
        SessionLanguage := 1036;
        CheckNames('WHERE(Zip)', 'DB:Ok: Expression non valide du type : table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('WHERE()', 'DB:Ok: Expression non valide du type : table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('SORTING()', 'DB:Ok: Expression non valide du type : table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('WHERE(NoSuch=FILTER(X),=FILTER())', 'DB:Ok: Expression non valide du type : table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_TranslatedCaption_Danish()
    // CLAIM: in a Danish session the Danish caption names the field; without one the English caption does, and the captions of other languages name none.
    begin
        Initialize();
        SessionLanguage := 1030;
        CheckNames('WHERE(Indkøber=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Buyer Ref=FILTER(1)) | Buyer Ref: 1 | 0');
        CheckNames('WHERE(Indkøber=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Buyer Ref=FILTER(1)) | Town: 8, Buyer Ref: 1 | 0');
        CheckNames('SORTING(Indkøber)', 'VERSION(1) SORTING(Buyer Ref) |  | 31');
        CheckNames('WHERE(Ind=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Buyer Ref=FILTER(1)) | Buyer Ref: 1 | 0');
        CheckNames('WHERE(Ind=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Buyer Ref=FILTER(1)) | Town: 8, Buyer Ref: 1 | 0');
        CheckNames('SORTING(Ind)', 'VERSION(1) SORTING(Buyer Ref) |  | 31');
        CheckNames('WHERE(Buyer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Buyer Ref=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Buyer Ref)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Debitor=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Debitor=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Debitor)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Customer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Customer Ref=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Customer Ref)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        CheckNames('WHERE(Customer R=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Customer R=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Customer Ref=FILTER(1)) | Town: 8, Customer Ref: 1 | 13');
        CheckNames('SORTING(Customer R)', 'VERSION(1) SORTING(Customer Ref) |  | 31');
        CheckNames('WHERE(Supplier=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Supplier=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Supplier=FILTER(1)) | Town: 8, Supplier: 1 | 0');
        CheckNames('SORTING(Supplier)', 'VERSION(1) SORTING(Supplier) |  | 31');
        CheckNames('WHERE(Lieferant=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Lieferant=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Lieferant)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Town=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(1)) | Town: 1 | 0');
        CheckNames('WHERE(Town=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Town)', 'VERSION(1) SORTING(Town) |  | 31');
        CheckNames('WHERE(Kunde=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Kunde=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Kunde)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Customer=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1)) | CustomerGroup: 1 | 11');
        CheckNames('WHERE(Customer=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(1),Town=FILTER(8)) | CustomerGroup: 1, Town: 8 | 11');
        CheckNames('SORTING(Customer)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Number=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Number=FILTER(1)) | Number: 1 | 0');
        CheckNames('WHERE(Number=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8),Number=FILTER(1)) | Town: 8, Number: 1 | 0');
        CheckNames('SORTING(Number)', 'VERSION(1) SORTING(Number) |  | 31');
        CheckNames('WHERE(Zahl=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Zahl=FILTER(1),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(Zahl)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SystemFieldCaption_Danish()
    // CLAIM: in a Danish session the Danish captions of the system fields name them and the English ones name none.
    begin
        Initialize();
        SessionLanguage := 1030;
        CheckNames('WHERE(Oprettet=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(Oprettet af=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created By=FILTER(==)) | Created By: == | 31');
        CheckNames('WHERE(Redigeret kl=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified At=FILTER(==)) | Modified At: == | 31');
        CheckNames('WHERE(Redigeret af=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified By=FILTER(==)) | Modified By: == | 31');
        CheckNames('WHERE(System-=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('WHERE(System-id=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('WHERE(System ID=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Created At=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(M=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Sys=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(Erstellt=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Malformed_Danish_RaisesInDanish()
    // CLAIM: in a Danish session the sentence of the error is Danish.
    begin
        Initialize();
        SessionLanguage := 1030;
        CheckNames('WHERE(Zip)', 'DB:Ok: Ugyldigt udtryk af typen: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('WHERE()', 'DB:Ok: Ugyldigt udtryk af typen: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('SORTING()', 'DB:Ok: Ugyldigt udtryk af typen: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('WHERE(NoSuch=FILTER(X),=FILTER())', 'DB:Ok: Ugyldigt udtryk af typen: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SpanishSession_ReadsItsCaptions()
    // CLAIM: in a Spanish session a name of no field is dropped, a caption and the caption of a system field name the field, and the sentence of the error is in that language.
    begin
        Initialize();
        SessionLanguage := 1034;
        CheckNames('WHERE(NoSuch=FILTER(X),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(NoSuch)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Town=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('WHERE(Customer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Supplier=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Created At=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Hora de c=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(Autor=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created By=FILTER(==)) | Created By: == | 31');
        CheckNames('WHERE(Gemaakt=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Gewijzigd door=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Systeem-id=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Id. de=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('WHERE()', 'DB:Ok: Expresión de tipo no válida: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_DutchSession_ReadsItsCaptions()
    // CLAIM: in a Dutch session a name of no field is dropped, a caption and the caption of a system field name the field, and the sentence of the error is in that language.
    begin
        Initialize();
        SessionLanguage := 1043;
        CheckNames('WHERE(NoSuch=FILTER(X),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(NoSuch)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Town=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('WHERE(Customer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Supplier=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Created At=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Hora de c=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Autor=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Gemaakt=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(Gewijzigd door=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified By=FILTER(==)) | Modified By: == | 31');
        CheckNames('WHERE(Systeem-id=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('WHERE(Id. de=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE()', 'DB:Ok: Ongeldige expressie met type: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_BelgianDutchSession_ReadsItsCaptions()
    // CLAIM: in a BelgianDutch session a name of no field is dropped, a caption and the caption of a system field name the field, and the sentence of the error is in that language.
    begin
        Initialize();
        SessionLanguage := 2067;
        CheckNames('WHERE(NoSuch=FILTER(X),Zip=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('SORTING(NoSuch)', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Town=FILTER(8))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Town=FILTER(8)) | Town: 8 | 31');
        CheckNames('WHERE(Customer Ref=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Customer Ref=FILTER(1)) | Customer Ref: 1 | 13');
        CheckNames('WHERE(Supplier=FILTER(1))', 'VERSION(1) SORTING(CustomerGroup) WHERE(Supplier=FILTER(1)) | Supplier: 1 | 0');
        CheckNames('WHERE(Created At=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Hora de c=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Autor=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE(Gemaakt=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Created At=FILTER(==)) | Created At: == | 31');
        CheckNames('WHERE(Gewijzigd door=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(Modified By=FILTER(==)) | Modified By: == | 31');
        CheckNames('WHERE(Systeem-id=FILTER())', 'VERSION(1) SORTING(CustomerGroup) WHERE(System ID=FILTER(==)) | System ID: == | 31');
        CheckNames('WHERE(Id. de=FILTER())', 'VERSION(1) SORTING(CustomerGroup) |  | 31');
        CheckNames('WHERE()', 'DB:Ok: Ongeldige expressie met type: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ConstValue_OptionMemberWithAFilterSign()
    // CLAIM: CONST takes an option member whose name holds a filter sign.
    begin
        Initialize();
        CheckNames('WHERE(State=CONST(Paid?))', 'VERSION(1) SORTING(CustomerGroup) WHERE(State=FILTER(Paid?)) | State: Paid? | 0');
        CheckNames('WHERE(State=CONST(A*))', 'VERSION(1) SORTING(CustomerGroup) WHERE(State=FILTER(A*)) | State: A* | 0');
        CheckNames('WHERE(State=CONST(@x))', 'VERSION(1) SORTING(CustomerGroup) WHERE(State=FILTER(@x)) | State: @x | 0');
        CheckNames('WHERE(State=CONST(<>Open))', 'InvalidOptionString: ''<>Open'' is not an option. The existing options are: Open,Paid?,A*,@x | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('WHERE(State=CONST(Pai?))', 'InvalidOptionString: ''Pai?'' is not an option. The existing options are: Open,Paid?,A*,@x | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_ConstValue_SingleQuotes_RaiseForOtherTypes()
    // CLAIM: single quotes are part of the value of CONST, so a field of another type cannot read it.
    begin
        Initialize();
        CheckKinds('WHERE(Status=CONST(''Open''))', 'InvalidOptionString: ''''Open'''' is not an option. The existing options are: Open,Released | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Amount=CONST(''5''))', 'Evaluate: The value "''5''" can''t be evaluated into type Integer. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Open=CONST(''Yes''))', 'Evaluate: The value "''Yes''" can''t be evaluated into type Boolean. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('WHERE(Unit Cost (LCY)=CONST(''5''))', 'Evaluate: The value "''5''" can''t be evaluated into type Decimal. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_TwoDirections_Raises()
    // CLAIM: ORDER with two directions raises, beside a dropped name too.
    begin
        Initialize();
        CheckKinds('SORTING(Code) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        CheckKinds('SORTING(Code) ORDER(Ascending,Descending) WHERE(NoSuch=FILTER(X),Code=FILTER(A))', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SyntaxError_BehindTimestamp_Raises()
    // CLAIM: a syntax error behind a condition on timestamp raises.
    begin
        Initialize();
        CheckNames('WHERE(timestamp=FILTER(1),=FILTER())', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        CheckNames('WHERE(T=FILTER(1),Zip)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(CustomerGroup) WHERE(CustomerGroup=FILTER(2)) | CustomerGroup: 2 | 12');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Parts_BehindTheWhere_AreRead()
    // CLAIM: SORTING and VERSION behind the WHERE are read.
    begin
        Initialize();
        CheckKinds('WHERE(Field99=FILTER(X),Code=FILTER(A)) SORTING(Code)', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A)) | Code: A | 1A');
        CheckKinds('WHERE(NoSuch=FILTER(X),Code=FILTER(A)) VERSION(1)', 'VERSION(1) SORTING(Code) WHERE(Code=FILTER(A)) | Code: A | 1A');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_TwoConditionsOnOneField_BesideADroppedOne()
    // CLAIM: of two conditions on one field the last one counts, also beside a dropped one.
    begin
        Initialize();
        CheckKinds('WHERE(Customer No.=FILTER(C1),Customer No.=FILTER(C2),Field99=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | 1B');
        Observer.Verify();
    end;
}
