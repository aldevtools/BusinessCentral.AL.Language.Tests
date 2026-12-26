// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160)
// Area: SetView on a table whose field names look like field numbers, and ORDER beside a SORTING, with and without names of no field.
//   Each view runs on a Record, a temporary Record, a RecordRef and a RecordRef of a temporary Record, with one expected result for all four:
//   the view, the filters and the rows in their order after the call, or the text of the error. Each has a filter before the call; a raise must
//   keep it.
// Facts:
//   A name written as a number (5, Field2, Field 8, in quotes too) is only ever a number: it names the field with that number, not the field
//   called so, and without a field of that number it names none.
//   The view finds the first key that starts with the fields of SORTING; names of no field do not count, and without any field it is the
//   primary key. ORDER has one direction, or as many as that key has fields, not as many as SORTING names. Where no key starts so, the fields of
//   SORTING count. Any other number raises.
//   A wrong number of directions raises after the view has set its key: the record keeps its filters and has that key. One direction for the
//   whole record stays; directions per field stay only while the key does. A syntax error, and a value the type cannot read, win over it.
//   One Descending also turns the primary key behind the key around; a Descending for every field of the key does not.
// Not here: how SetView reads the rest of its text (SetViewReadingRule.al).
// BC versions: 27.5+

// local object: the tests assert its field names, which look like numbers of other fields, and the order of its rows by key.
table 92993 "REC SetView Digits Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Customer No."; Code[20]) { }
        field(3; Field2; Code[20]) { }
        field(4; Amount; Integer) { }
        field(5; Region; Code[10]) { Caption = 'Area'; }
        field(6; "5"; Code[20]) { }
        field(7; "Field 8"; Code[20]) { }
        field(8; Name; Code[20]) { }
        field(9; Field99; Code[20]) { }
        field(10; "77"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByRegion; Region, "Code") { }
        key(ByCustomer; "Customer No.", Region) { }
        key(ByAmount; Amount, Region, "Customer No.") { }
    }
}

// local object: a table with two fields in its primary key.
table 92995 "REC SetView Pair Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Region; Code[10]) { }
        field(2; "Code"; Code[20]) { }
        field(3; Amount; Integer) { }
    }

    keys
    {
        key(PK; Region, "Code") { Clustered = true; }
    }
}

codeunit 92994 "REC SetView Digits Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        ViewBefore: Text;

    local procedure Initialize()
    var
        Row: Record "REC SetView Digits Row";
        PairRow: Record "REC SetView Pair Row";
    begin
        Row.DeleteAll();
        PairRow.DeleteAll();
        Clear(Observer);
        ViewBefore := 'WHERE(Amount=FILTER(2))';
    end;

    // The one expected result of `View` on the four receivers.
    local procedure CheckView(View: Text; Expected: Text)
    var
        Row: Record "REC SetView Digits Row";
        TempRow: Record "REC SetView Digits Row" temporary;
        Ref: RecordRef;
    begin
        Seed(Row);
        Seed(TempRow);
        Commit();
        asserterror SetRecordView(Row, View);
        Check('Record', View, Raised(View) + Shown(Row), Expected);
        Row.Reset();
        Ref.GetTable(Row);
        Ref.SetView(ViewBefore);
        asserterror SetRefView(Ref, View);
        Check('RecordRef', View, Raised(View) + ShownRef(Ref), Expected);
        asserterror SetRecordView(TempRow, View);
        Check('temporary Record', View, Raised(View) + Shown(TempRow), Expected);
        Clear(Ref);
        TempRow.Reset();
        Ref.GetTable(TempRow);
        Ref.SetView(ViewBefore);
        asserterror SetRefView(Ref, View);
        Check('temporary RecordRef', View, Raised(View) + ShownRef(Ref), Expected);
    end;

    // The same on the table with two fields in its primary key.
    local procedure CheckPair(View: Text; Expected: Text)
    var
        Row: Record "REC SetView Pair Row";
        TempRow: Record "REC SetView Pair Row" temporary;
        Ref: RecordRef;
    begin
        SeedPair(Row);
        SeedPair(TempRow);
        Commit();
        asserterror SetPairView(Row, View);
        Check('Record', View, Raised(View) + ShownPair(Row), Expected);
        Row.Reset();
        Ref.GetTable(Row);
        Ref.SetView(ViewBefore);
        asserterror SetRefView(Ref, View);
        Check('RecordRef', View, Raised(View) + ShownRef(Ref), Expected);
        asserterror SetPairView(TempRow, View);
        Check('temporary Record', View, Raised(View) + ShownPair(TempRow), Expected);
        Clear(Ref);
        TempRow.Reset();
        Ref.GetTable(TempRow);
        Ref.SetView(ViewBefore);
        asserterror SetRefView(Ref, View);
        Check('temporary RecordRef', View, Raised(View) + ShownRef(Ref), Expected);
    end;

    local procedure Check(Receiver: Text; View: Text; Actual: Text; Expected: Text)
    begin
        Observer.Observe(Receiver + ' ' + View, Actual);
        Observer.Expect(Receiver + ' ' + View, Expected);
    end;

    // Both end with an error of their own, so that a call that raises and one that does not are read alike.
    local procedure SetRecordView(var Row: Record "REC SetView Digits Row"; View: Text)
    begin
        Row.SetView(View);
        Error('no error');
    end;

    local procedure SetPairView(var Row: Record "REC SetView Pair Row"; View: Text)
    begin
        Row.SetView(View);
        Error('no error');
    end;

    local procedure SetRefView(var Ref: RecordRef; View: Text)
    begin
        Ref.SetView(View);
        Error('no error');
    end;

    // The error, with <view> for the text of the view, or nothing where SetView did not raise.
    local procedure Raised(View: Text): Text
    begin
        if GetLastErrorText() = 'no error' then
            exit('');
        exit(GetLastErrorCode() + ': ' + GetLastErrorText().Replace(View, '<view>') + ' | ');
    end;

    local procedure Shown(var Row: Record "REC SetView Digits Row") Result: Text
    begin
        Result := Row.GetView() + ' | ' + Row.GetFilters() + ' | ';
        if Row.FindSet() then
            repeat
                Result += Row."Code";
            until Row.Next() = 0;
    end;

    local procedure ShownPair(var Row: Record "REC SetView Pair Row") Result: Text
    begin
        Result := Row.GetView() + ' | ' + Row.GetFilters() + ' | ';
        if Row.FindSet() then
            repeat
                Result += Row.Region + Row."Code";
            until Row.Next() = 0;
    end;

    local procedure ShownRef(var Ref: RecordRef) Result: Text
    begin
        Result := Ref.GetView() + ' | ' + Ref.GetFilters() + ' | ';
        if Ref.FindSet() then
            repeat
                Result += Format(Ref.FieldIndex(1).Value());
                if Ref.Number() = Database::"REC SetView Pair Row" then
                    Result += Format(Ref.Field(2).Value());
            until Ref.Next() = 0;
    end;

    local procedure Seed(var Row: Record "REC SetView Digits Row")
    begin
        Row.Reset();
        Row.DeleteAll();
        Add(Row, 'A', 'C1', 'X', 1, 'S', 'P', 'V', 'Q');
        Add(Row, 'B', 'C2', 'C1', 2, 'N', 'N', 'U', 'V');
        Add(Row, 'C', 'C1', 'W', 1, 'S', 'O', 'Q', 'U');
        Add(Row, 'D', 'C3', 'C2', 1, 'N', 'S', 'W', 'R');
        Add(Row, 'E', 'C2', 'X', 2, 'N', 'P', 'V', 'V');
        Add(Row, 'F', 'C1', 'W', 2, 'S', 'N', 'U', 'Q');
        Row.SetView(ViewBefore);
    end;

    local procedure Add(var Row: Record "REC SetView Digits Row"; NewCode: Code[20]; CustomerNo: Code[20]; Field2: Code[20]; Amount: Integer; Region: Code[10]; Five: Code[20]; Eight: Code[20]; Name: Code[20])
    begin
        Row.Init();
        Row."Code" := NewCode;
        Row."Customer No." := CustomerNo;
        Row.Field2 := Field2;
        Row.Amount := Amount;
        Row.Region := Region;
        Row."5" := Five;
        Row."Field 8" := Eight;
        Row.Name := Name;
        Row.Field99 := Name;
        Row."77" := Eight;
        Row.Insert();
    end;

    local procedure SeedPair(var Row: Record "REC SetView Pair Row")
    begin
        Row.Reset();
        Row.DeleteAll();
        AddPair(Row, 'N', 'A', 1);
        AddPair(Row, 'N', 'B', 2);
        AddPair(Row, 'S', 'A', 2);
        AddPair(Row, 'S', 'B', 1);
        Row.SetView(ViewBefore);
    end;

    local procedure AddPair(var Row: Record "REC SetView Pair Row"; Region: Code[10]; NewCode: Code[20]; Amount: Integer)
    begin
        Row.Init();
        Row.Region := Region;
        Row."Code" := NewCode;
        Row.Amount := Amount;
        Row.Insert();
    end;

    [Test]
    procedure SetView_NameThatLooksLikeANumber_NamesTheFieldWithThatNumber()
    // CLAIM: Field2 and 5 name the fields 2 and 5, not the fields called so.
    begin
        Initialize();
        CheckView('WHERE(Field2=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(field2=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE("Field2"=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(5=FILTER(P))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(P)) | Area: P | ');
        CheckView('WHERE("5"=FILTER(P))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(P)) | Area: P | ');
        CheckView('WHERE(Field 8=FILTER(U))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(U)) | Name: U | C');
        CheckView('SORTING(Field2)', 'VERSION(1) SORTING(Customer No.,Area) |  | ACFBED');
        CheckView('SORTING(5)', 'VERSION(1) SORTING(Area,Code) |  | BDEACF');
        CheckView('SORTING(Field 8)', 'VERSION(1) SORTING(Name) |  | AFDCBE');
        CheckView('SORTING(field2) ORDER(Descending)', 'VERSION(1) SORTING(Customer No.,Area) ORDER(Descending) |  | DEBFCA');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NumberInAnotherForm_NamesTheFieldWithThatNumber()
    // CLAIM: another form of the number that is the name of no field names the field with that number.
    begin
        Initialize();
        CheckView('WHERE(2=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(02=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(Field 2=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(Field02=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(Field5=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | BDE');
        CheckView('WHERE(05=FILTER(N))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | BDE');
        CheckView('WHERE(8=FILTER(Q))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(Q)) | Name: Q | AF');
        CheckView('WHERE(Field8=FILTER(Q))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(Q)) | Name: Q | AF');
        CheckView('SORTING(2)', 'VERSION(1) SORTING(Customer No.,Area) |  | ACFBED');
        CheckView('SORTING(Field 2)', 'VERSION(1) SORTING(Customer No.,Area) |  | ACFBED');
        CheckView('SORTING(Field5)', 'VERSION(1) SORTING(Area,Code) |  | BDEACF');
        CheckView('SORTING(Field8)', 'VERSION(1) SORTING(Name) |  | AFDCBE');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_FieldBesideOneNamedAsItsNumber_IsTheOneNamed()
    // CLAIM: a field keeps its condition where another field is called as its number is written.
    begin
        Initialize();
        CheckView('WHERE(Customer No.=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(Customer No.=FILTER(C1),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(NoSuch=FILTER(X),Customer No.=FILTER(C1),Amount=FILTER(>0))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1),Amount=FILTER(>0)) | Customer No.: C1, Amount: >0 | ACF');
        CheckView('WHERE(Cust=FILTER(C1))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(Customer No.=FILTER())', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(==)) | Customer No.: == | ABCDEF');
        CheckView('WHERE(Customer No.=CONST(C1),Region=FILTER(N),NoSuch=CONST(X))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1),Area=FILTER(N)) | Customer No.: C1, Area: N | ');
        CheckView('WHERE(Region=FILTER(N),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | BDE');
        CheckView('WHERE(Name=FILTER(Q),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Name=FILTER(Q)) | Name: Q | AF');
        CheckView('WHERE(Customer No.=FILTER(C1),Field2=FILTER(X),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(X)) | Customer No.: X | ');
        CheckView('WHERE(Field2=FILTER(C1),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Customer No.=FILTER(C1)) | Customer No.: C1 | ACF');
        CheckView('WHERE(Area=FILTER(N),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Area=FILTER(N)) | Area: N | BDE');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_SortingBesideFieldNamedAsNumber_IsTheOneNamed()
    // CLAIM: a field keeps its place in SORTING where another field is called as its number is written.
    begin
        Initialize();
        CheckView('SORTING(Customer No.,NoSuch)', 'VERSION(1) SORTING(Customer No.,Area) |  | ACFBED');
        CheckView('SORTING(NoSuch,Customer No.) ORDER(Descending)', 'VERSION(1) SORTING(Customer No.,Area) ORDER(Descending) |  | DEBFCA');
        CheckView('SORTING(Cust)', 'VERSION(1) SORTING(Customer No.,Area) |  | ACFBED');
        CheckView('SORTING(NoSuch,Region)', 'VERSION(1) SORTING(Area,Code) |  | BDEACF');
        CheckView('SORTING(Field2,NoSuch)', 'VERSION(1) SORTING(Customer No.,Area) |  | ACFBED');
        CheckView('SORTING(NoSuch,Name)', 'VERSION(1) SORTING(Name) |  | AFDCBE');
        CheckView('SORTING(Customer No.) WHERE(NoSuch=FILTER(X),Region=FILTER(N))', 'VERSION(1) SORTING(Customer No.,Area) WHERE(Area=FILTER(N)) | Area: N | BED');
        CheckView('SORTING(Customer No.,NoSuch) WHERE(Customer No.=FILTER(C2),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Customer No.,Area) WHERE(Customer No.=FILTER(C2)) | Customer No.: C2 | BE');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_DroppedNameOfTwo_CountsTheKeyFields()
    // CLAIM: one direction or one for the field that is left: the name of no field does not count.
    begin
        Initialize();
        CheckView('SORTING(Code,NoSuch) ORDER(Ascending)', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('SORTING(Code,NoSuch) ORDER(Descending)', 'VERSION(1) SORTING(Code) ORDER(Descending) |  | FEDCBA');
        CheckView('SORTING(Code,NoSuch) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Code,NoSuch) ORDER(Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Code,NoSuch) ORDER(Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Code,NoSuch) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,Code) ORDER(Ascending)', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('SORTING(NoSuch,Code) ORDER(Descending)', 'VERSION(1) SORTING(Code) ORDER(Descending) |  | FEDCBA');
        CheckView('SORTING(NoSuch,Code) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,Code) ORDER(Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,Code) ORDER(Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,Code) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_DroppedNameOfThree_CountsTheKeyFields()
    // CLAIM: two directions for the two fields that are left, three raise.
    begin
        Initialize();
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) |  | EDBFCA');
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) |  | ACFBDE');
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Descending,Ascending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Ascending,Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Descending,Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,Region,Code) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) |  | EDBFCA');
        CheckView('SORTING(NoSuch,Region,Code) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) |  | ACFBDE');
        CheckView('SORTING(NoSuch,Region,Code) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,Region,Code) ORDER(Descending,Ascending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,Region,Code) ORDER(Ascending,Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,Code,NoSuch) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) |  | EDBFCA');
        CheckView('SORTING(Region,Code,NoSuch) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) |  | ACFBDE');
        CheckView('SORTING(Region,Code,NoSuch) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,Code,NoSuch) ORDER(Descending,Ascending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,Code,NoSuch) ORDER(Ascending,Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_TwoDroppedNames_CountsTheKeyFields()
    // CLAIM: the directions are for the fields of the key the one field that is left starts.
    begin
        Initialize();
        CheckView('SORTING(NoSuch,Region,NoSuch2) ORDER(Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(NoSuch,Region,NoSuch2) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) |  | EDBFCA');
        CheckView('SORTING(NoSuch,Region,NoSuch2) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) |  | ACFBDE');
        CheckView('SORTING(NoSuch,Region,NoSuch2) ORDER(Descending,Ascending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,Region,NoSuch2) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,Region,NoSuch2) ORDER(Ascending,Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_AllNamesDropped_CountsTheKeyFields()
    // CLAIM: the directions are for the primary key.
    begin
        Initialize();
        CheckView('SORTING(NoSuch) ORDER(Ascending)', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('SORTING(NoSuch) ORDER(Descending)', 'VERSION(1) SORTING(Code) ORDER(Descending) |  | FEDCBA');
        CheckView('SORTING(NoSuch) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch) ORDER(Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,NoSuch2) ORDER(Ascending)', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('SORTING(NoSuch,NoSuch2) ORDER(Descending)', 'VERSION(1) SORTING(Code) ORDER(Descending) |  | FEDCBA');
        CheckView('SORTING(NoSuch,NoSuch2) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,NoSuch2) ORDER(Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,NoSuch2) ORDER(Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(NoSuch,NoSuch2) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_WithoutADroppedName_CountsTheKeyFields()
    // CLAIM: as many directions as the key has fields, also where SORTING names only its start.
    begin
        Initialize();
        CheckView('SORTING(Code) ORDER(Ascending)', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('SORTING(Code) ORDER(Descending)', 'VERSION(1) SORTING(Code) ORDER(Descending) |  | FEDCBA');
        CheckView('SORTING(Code) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Code) ORDER(Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,Code) ORDER(Ascending)', 'VERSION(1) SORTING(Area,Code) |  | BDEACF');
        CheckView('SORTING(Region,Code) ORDER(Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(Region,Code) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) |  | EDBFCA');
        CheckView('SORTING(Region,Code) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) |  | ACFBDE');
        CheckView('SORTING(Region,Code) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(Region,Code) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Cust) ORDER(Descending)', 'VERSION(1) SORTING(Customer No.,Area) ORDER(Descending) |  | DEBFCA');
        CheckView('SORTING(Cust) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Customer No.,Area) ORDER(Ascending,Descending) |  | ACFBED');
        CheckView('SORTING(Customer No.,Region) ORDER(Descending)', 'VERSION(1) SORTING(Customer No.,Area) ORDER(Descending) |  | DEBFCA');
        CheckView('SORTING(Customer No.,Region) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Customer No.,Area) ORDER(Ascending,Descending) |  | ACFBED');
        CheckView('SORTING(Customer No.,Region) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Customer No.,Area) ORDER(Descending,Ascending) |  | DBEACF');
        CheckView('SORTING(Customer No.,Region) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Customer No.,Area) ORDER(Descending) |  | DBEACF');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_WithoutSorting_CountsTheKeyFields()
    // CLAIM: ORDER alone is for the primary key, and ORDER may stand before SORTING.
    begin
        Initialize();
        CheckView('ORDER(Ascending)', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('ORDER(Descending)', 'VERSION(1) SORTING(Code) ORDER(Descending) |  | FEDCBA');
        CheckView('ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('ORDER(Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('ORDER(Ascending,Descending) WHERE(NoSuch=FILTER(X),Code=FILTER(A))', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('ORDER(Descending) WHERE(NoSuch=FILTER(X),Region=FILTER(N))', 'VERSION(1) SORTING(Code) ORDER(Descending) WHERE(Area=FILTER(N)) | Area: N | EDB');
        CheckView('ORDER(Ascending,Descending) SORTING(Region,Code)', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) |  | EDBFCA');
        CheckView('ORDER(Descending,Ascending) SORTING(Region,NoSuch,Code)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) |  | ACFBDE');
        CheckView('ORDER(Ascending,Descending) SORTING(Code)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('ORDER(Descending) SORTING(NoSuch,Region)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending) |  | FCAEDB');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_NameOfANumberNoFieldHas_NamesNothing()
    // CLAIM: a name written as a number no field has names nothing, also where a field is called so.
    begin
        Initialize();
        CheckView('WHERE(Field99=FILTER(Q))', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('WHERE(Field 99=FILTER(Q))', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('WHERE(99=FILTER(Q))', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('WHERE(77=FILTER(U))', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('WHERE(Field77=FILTER(U))', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('WHERE("77"=FILTER(U))', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('SORTING(Field99)', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('SORTING(77)', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('WHERE(Field99=FILTER(Q),NoSuch=FILTER(X))', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('WHERE(Field98=FILTER(Q),Field99=FILTER(Q))', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('SORTING(77,NoSuch)', 'VERSION(1) SORTING(Code) |  | ABCDEF');
        CheckView('WHERE(3=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Field2=FILTER(X)) | Field2: X | AE');
        CheckView('WHERE(Field3=FILTER(X))', 'VERSION(1) SORTING(Code) WHERE(Field2=FILTER(X)) | Field2: X | AE');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_StartOfALongerKey_CountsTheKeyFields()
    // CLAIM: as many directions as the key has fields, not as SORTING names.
    begin
        Initialize();
        CheckView('SORTING(Amount) ORDER(Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) |  | FEBCAD');
        CheckView('SORTING(Amount) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount) ORDER(Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount) ORDER(Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount) ORDER(Ascending,Descending,Ascending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Ascending,Descending,Ascending) |  | ACDFBE');
        CheckView('SORTING(Amount) ORDER(Descending,Ascending,Ascending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending,Ascending,Ascending) |  | BEFDAC');
        CheckView('SORTING(Amount) ORDER(Ascending,Ascending,Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Ascending,Ascending,Descending) |  | DACBEF');
        CheckView('SORTING(Amount) ORDER(Descending,Descending,Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) |  | FBEACD');
        CheckView('SORTING(Amount) ORDER(Ascending,Descending,Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount,Region) ORDER(Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) |  | FEBCAD');
        CheckView('SORTING(Amount,Region) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount,Region) ORDER(Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount,Region) ORDER(Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount,Region) ORDER(Ascending,Descending,Ascending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Ascending,Descending,Ascending) |  | ACDFBE');
        CheckView('SORTING(Amount,Region) ORDER(Descending,Descending,Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) |  | FBEACD');
        CheckView('SORTING(Amount,Region) ORDER(Descending,Ascending,Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending,Ascending,Descending) |  | BEFDAC');
        CheckView('SORTING(Amount,Region,Customer No.) ORDER(Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) |  | FEBCAD');
        CheckView('SORTING(Amount,Region,Customer No.) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount,Region,Customer No.) ORDER(Ascending,Descending,Ascending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Ascending,Descending,Ascending) |  | ACDFBE');
        CheckView('SORTING(Amount,Region,Customer No.) ORDER(Descending,Ascending,Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending,Ascending,Descending) |  | BEFDAC');
        CheckView('SORTING(Amount,Region,Customer No.) ORDER(Descending,Descending,Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) |  | FBEACD');
        CheckView('SORTING(Amount,Region,Customer No.) ORDER(Descending,Descending,Ascending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending,Descending,Ascending) |  | FBEACD');
        CheckView('SORTING(Amount,Region,Customer No.) ORDER(Ascending,Ascending,Ascending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) |  | DACBEF');
        CheckView('SORTING(Amount,NoSuch) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount,NoSuch) ORDER(Ascending,Descending,Ascending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Ascending,Descending,Ascending) |  | ACDFBE');
        CheckView('SORTING(Amount,NoSuch,Region) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Amount,NoSuch,Region) ORDER(Ascending,Descending,Ascending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Ascending,Descending,Ascending) |  | ACDFBE');
        CheckView('SORTING(Amount,NoSuch,Region) ORDER(Descending,Descending,Descending)', 'VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) |  | FBEACD');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_SortingWithoutAKey_CountsTheKeyFields()
    // CLAIM: as many directions as SORTING names fields.
    begin
        Initialize();
        CheckView('SORTING(Name) ORDER(Ascending)', 'VERSION(1) SORTING(Name) |  | AFDCBE');
        CheckView('SORTING(Name) ORDER(Descending)', 'VERSION(1) SORTING(Name) ORDER(Descending) |  | EBCDFA');
        CheckView('SORTING(Name) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Name) WHERE(Amount=FILTER(2)) | Amount: 2 | FBE');
        CheckView('SORTING(Name) ORDER(Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Name) WHERE(Amount=FILTER(2)) | Amount: 2 | FBE');
        CheckView('SORTING(Name,Amount) ORDER(Ascending)', 'VERSION(1) SORTING(Name,Amount) |  | AFDCBE');
        CheckView('SORTING(Name,Amount) ORDER(Descending)', 'VERSION(1) SORTING(Name,Amount) ORDER(Descending) |  | EBCDFA');
        CheckView('SORTING(Name,Amount) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Name,Amount) ORDER(Ascending,Descending) |  | FADCBE');
        CheckView('SORTING(Name,Amount) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Name,Amount) ORDER(Descending,Ascending) |  | BECDAF');
        CheckView('SORTING(Name,Amount) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Name,Amount) ORDER(Descending) |  | BECDFA');
        CheckView('SORTING(Name,Amount) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Name,Amount) WHERE(Amount=FILTER(2)) | Amount: 2 | FBE');
        CheckView('SORTING(Name,NoSuch,Amount) ORDER(Descending)', 'VERSION(1) SORTING(Name,Amount) ORDER(Descending) |  | EBCDFA');
        CheckView('SORTING(Name,NoSuch,Amount) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Name,Amount) ORDER(Ascending,Descending) |  | FADCBE');
        CheckView('SORTING(Name,NoSuch,Amount) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Name,Amount) ORDER(Descending,Ascending) |  | BECDAF');
        CheckView('SORTING(Name,NoSuch,Amount) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Name,Amount) ORDER(Descending) |  | BECDFA');
        CheckView('SORTING(Name,NoSuch,Amount) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Name,Amount) WHERE(Amount=FILTER(2)) | Amount: 2 | FBE');
        CheckView('SORTING(Code,Region) ORDER(Descending)', 'VERSION(1) SORTING(Code,Area) ORDER(Descending) |  | FEDCBA');
        CheckView('SORTING(Code,Region) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Code,Area) ORDER(Ascending,Descending) |  | ABCDEF');
        CheckView('SORTING(Code,Region) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Code,Area) ORDER(Descending,Ascending) |  | FEDCBA');
        CheckView('SORTING(Code,Region) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Code,Area) ORDER(Descending) |  | FEDCBA');
        CheckView('SORTING(Region,Name) ORDER(Descending)', 'VERSION(1) SORTING(Area,Name) ORDER(Descending) |  | CFAEBD');
        CheckView('SORTING(Region,Name) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Area,Name) ORDER(Ascending,Descending) |  | BEDCAF');
        CheckView('SORTING(Region,Name) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Area,Name) ORDER(Descending,Ascending) |  | AFCDBE');
        CheckView('SORTING(Region,Name) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Area,Name) ORDER(Descending) |  | CAFBED');
        CheckView('SORTING(Region,Name) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Name) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,Code,Name) ORDER(Descending)', 'VERSION(1) SORTING(Area,Code,Name) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(Region,Code,Name) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code,Name) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,Code,Name) ORDER(Ascending,Descending,Ascending)', 'VERSION(1) SORTING(Area,Code,Name) ORDER(Ascending,Descending,Ascending) |  | EDBFCA');
        CheckView('SORTING(Region,Code,Name) ORDER(Descending,Ascending,Descending)', 'VERSION(1) SORTING(Area,Code,Name) ORDER(Descending,Ascending,Descending) |  | ACFBDE');
        CheckView('SORTING(Region,Code,Name) ORDER(Descending,Descending,Descending)', 'VERSION(1) SORTING(Area,Code,Name) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(Region,Amount,Name) ORDER(Ascending,Descending,Ascending)', 'VERSION(1) SORTING(Area,Amount,Name) ORDER(Ascending,Descending,Ascending) |  | BEDFAC');
        CheckView('SORTING(Region,Amount,Name) ORDER(Descending,Descending,Ascending)', 'VERSION(1) SORTING(Area,Amount,Name) ORDER(Descending,Descending,Ascending) |  | FACBED');
        CheckView('SORTING(Region,Amount,Name) ORDER(Descending,Descending,Descending)', 'VERSION(1) SORTING(Area,Amount,Name) ORDER(Descending) |  | FCABED');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_WithWhere_CountsAlike()
    // CLAIM: the directions count alike beside a WHERE.
    begin
        Initialize();
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Ascending,Descending) WHERE(Region=FILTER(N))', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) WHERE(Area=FILTER(N)) | Area: N | EDB');
        CheckView('SORTING(Region,NoSuch,Code) ORDER(Ascending,Descending) WHERE(NoSuch=FILTER(X),Region=FILTER(N))', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) WHERE(Area=FILTER(N)) | Area: N | EDB');
        CheckView('SORTING(Code,NoSuch) ORDER(Ascending,Descending) WHERE(Region=FILTER(N))', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Code,NoSuch) ORDER(Ascending,Descending) WHERE(NoSuch=FILTER(X),Region=FILTER(N))', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,Code) ORDER(Descending,Ascending) WHERE(Region=FILTER(N))', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) WHERE(Area=FILTER(N)) | Area: N | BDE');
        CheckView('SORTING(Region,Code) ORDER(Descending,Ascending) WHERE(NoSuch=FILTER(X),Region=FILTER(N))', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) WHERE(Area=FILTER(N)) | Area: N | BDE');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_Words_ReadsOrRaises()
    // CLAIM: a direction is Ascending, Descending, their short forms, 0 or 1; another word or an empty one raises.
    begin
        Initialize();
        CheckView('SORTING(Region) ORDER(0)', 'VERSION(1) SORTING(Area,Code) |  | BDEACF');
        CheckView('SORTING(Region) ORDER(1)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(Region,Code) ORDER(1,0)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) |  | ACFBDE');
        CheckView('SORTING(Region) ORDER(desc)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(Region) ORDER(Asc)', 'VERSION(1) SORTING(Area,Code) |  | BDEACF');
        CheckView('SORTING(Region) ORDER(DESCENDING)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending) |  | FCAEDB');
        CheckView('SORTING(Region) ORDER(Down)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region) ORDER(2)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region) ORDER(Descending,)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region) ORDER(,Descending)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,Code) ORDER(Descending,)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,NoSuch) ORDER(Down)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Region,NoSuch) ORDER(1,0)', 'VERSION(1) SORTING(Area,Code) ORDER(Descending,Ascending) |  | ACFBDE');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_BadCountBesideAnotherError_RaisesTheOther()
    // CLAIM: a value the type cannot read wins over a wrong number of directions, with the WHERE behind the ORDER or before it, and so does a syntax error in a WHERE behind it.
    begin
        Initialize();
        CheckView('SORTING(Code) ORDER(Ascending,Descending) WHERE(Region)', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Code) ORDER(Ascending,Descending) WHERE(Amount=FILTER(abc))', 'InvalidFilterExpression:Evaluate: The value "abc" can''t be evaluated into type Integer. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('WHERE(Amount=FILTER(abc)) SORTING(Code) ORDER(Ascending,Descending)', 'InvalidFilterExpression:Evaluate: The value "abc" can''t be evaluated into type Integer. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('SORTING(Code) ORDER(Ascending,Descending) WHERE(=FILTER(X))', 'DB:Ok: Invalid expression of type: table view.\<view> | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_PrimaryKeyOfTwoFields_CountsTheKeyFields()
    // CLAIM: ORDER alone and beside a name of no field takes two directions where the primary key has two fields.
    begin
        Initialize();
        CheckPair('ORDER(Ascending)', 'VERSION(1) SORTING(Region,Code) |  | NANBSASB');
        CheckPair('ORDER(Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending) |  | SBSANBNA');
        CheckPair('ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Ascending,Descending) |  | NBNASBSA');
        CheckPair('ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending,Ascending) |  | SASBNANB');
        CheckPair('ORDER(Descending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending) |  | SBSANBNA');
        CheckPair('ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Region,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | NBSA');
        CheckPair('ORDER(Ascending,Descending) WHERE(NoSuch=FILTER(X),Amount=FILTER(1))', 'VERSION(1) SORTING(Region,Code) ORDER(Ascending,Descending) WHERE(Amount=FILTER(1)) | Amount: 1 | NASB');
        CheckPair('SORTING(NoSuch) ORDER(Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending) |  | SBSANBNA');
        CheckPair('SORTING(NoSuch) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Ascending,Descending) |  | NBNASBSA');
        CheckPair('SORTING(NoSuch) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending,Ascending) |  | SASBNANB');
        CheckPair('SORTING(NoSuch) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending) |  | SBSANBNA');
        CheckPair('SORTING(NoSuch) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Region,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | NBSA');
        CheckPair('SORTING(Region) ORDER(Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending) |  | SBSANBNA');
        CheckPair('SORTING(Region) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Ascending,Descending) |  | NBNASBSA');
        CheckPair('SORTING(Region) ORDER(Descending,Ascending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending,Ascending) |  | SASBNANB');
        CheckPair('SORTING(Region) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending) |  | SBSANBNA');
        CheckPair('SORTING(Region) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Region,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | NBSA');
        CheckPair('SORTING(NoSuch,Region) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Ascending,Descending) |  | NBNASBSA');
        CheckPair('SORTING(NoSuch,Region) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending) |  | SBSANBNA');
        CheckPair('SORTING(Region,Code) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Ascending,Descending) |  | NBNASBSA');
        CheckPair('SORTING(Region,Code) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Region,Code) ORDER(Descending) |  | SBSANBNA');
        CheckPair('SORTING(Region,Code) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Region,Code) WHERE(Amount=FILTER(2)) | Amount: 2 | NBSA');
        CheckPair('SORTING(Code) ORDER(Descending)', 'VERSION(1) SORTING(Code) ORDER(Descending) |  | SBNBSANA');
        CheckPair('SORTING(Code) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | SANB');
        CheckPair('SORTING(Code) ORDER(Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | SANB');
        CheckPair('SORTING(Amount) ORDER(Descending)', 'VERSION(1) SORTING(Amount) ORDER(Descending) |  | SANBSBNA');
        CheckPair('SORTING(Amount) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount) WHERE(Amount=FILTER(2)) | Amount: 2 | NBSA');
        CheckPair('SORTING(Amount) ORDER(Descending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount) WHERE(Amount=FILTER(2)) | Amount: 2 | NBSA');
        CheckPair('SORTING(Amount,Region) ORDER(Descending)', 'VERSION(1) SORTING(Amount,Region) ORDER(Descending) |  | SANBSBNA');
        CheckPair('SORTING(Amount,Region) ORDER(Ascending,Descending)', 'VERSION(1) SORTING(Amount,Region) ORDER(Ascending,Descending) |  | SBNASANB');
        CheckPair('SORTING(Amount,Region) ORDER(Descending,Descending)', 'VERSION(1) SORTING(Amount,Region) ORDER(Descending) |  | SANBSBNA');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_WrongCount_AfterDescending_CountsTheKeyFields()
    // CLAIM: a wrong number of directions leaves the filters and sets the key.
    begin
        Initialize();
        ViewBefore := 'SORTING(Region,Code) ORDER(Descending) WHERE(Amount=FILTER(2))';
        CheckView(' SORTING(Amount,NoSuch) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) WHERE(Amount=FILTER(2)) | Amount: 2 | FEB');
        CheckView(' SORTING(Code) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) ORDER(Descending) WHERE(Amount=FILTER(2)) | Amount: 2 | FEB');
        CheckView(' SORTING(Region,NoSuch,Code) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) ORDER(Descending) WHERE(Amount=FILTER(2)) | Amount: 2 | FEB');
        CheckView(' SORTING(Name) ORDER(Ascending,Descending) WHERE(Region=FILTER(S))', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Amount=FILTER(2)) | Amount: 2 | EBF');
        CheckView(' WHERE(Region=FILTER(S)) SORTING(Amount) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) WHERE(Amount=FILTER(2)) | Amount: 2 | FEB');
        CheckView(' ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) ORDER(Descending) WHERE(Amount=FILTER(2)) | Amount: 2 | FEB');
        CheckView(' ORDER(Ascending,Descending) SORTING(Region)', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) |  | EDBFCA');
        CheckView(' ORDER(Ascending,Descending) SORTING(Amount)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) WHERE(Amount=FILTER(2)) | Amount: 2 | FEB');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_WrongCount_AfterMixed_CountsTheKeyFields()
    // CLAIM: a wrong number of directions leaves the filters and sets the key.
    begin
        Initialize();
        ViewBefore := 'SORTING(Region,Code) ORDER(Ascending,Descending) WHERE(Amount=FILTER(2))';
        CheckView('  SORTING(Amount,NoSuch) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('  SORTING(Code) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('  SORTING(Region,NoSuch,Code) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) WHERE(Amount=FILTER(2)) | Amount: 2 | EBF');
        CheckView('  SORTING(Name) ORDER(Ascending,Descending) WHERE(Region=FILTER(S))', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Name) WHERE(Amount=FILTER(2)) | Amount: 2 | FBE');
        CheckView('  WHERE(Region=FILTER(S)) SORTING(Amount) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('  ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        CheckView('  ORDER(Ascending,Descending) SORTING(Region)', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) |  | EDBFCA');
        CheckView('  ORDER(Ascending,Descending) SORTING(Amount)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) WHERE(Amount=FILTER(2)) | Amount: 2 | BEF');
        Observer.Verify();
    end;

    [Test]
    procedure SetView_Order_WrongCount_AfterWithoutKey_CountsTheKeyFields()
    // CLAIM: a wrong number of directions leaves the filters and sets the key.
    begin
        Initialize();
        ViewBefore := 'SORTING(Name) ORDER(Descending) WHERE(Amount=FILTER(2),Region=FILTER(N))';
        CheckView('   SORTING(Amount,NoSuch) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) WHERE(Amount=FILTER(2),Area=FILTER(N)) | Amount: 2, Area: N | EB');
        CheckView('   SORTING(Code) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) ORDER(Descending) WHERE(Amount=FILTER(2),Area=FILTER(N)) | Amount: 2, Area: N | EB');
        CheckView('   SORTING(Region,NoSuch,Code) ORDER(Ascending,Descending,Ascending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Area,Code) ORDER(Descending) WHERE(Amount=FILTER(2),Area=FILTER(N)) | Amount: 2, Area: N | EB');
        CheckView('   SORTING(Name) ORDER(Ascending,Descending) WHERE(Region=FILTER(S))', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Amount=FILTER(2),Area=FILTER(N)) | Amount: 2, Area: N | EB');
        CheckView('   WHERE(Region=FILTER(S)) SORTING(Amount) ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) WHERE(Amount=FILTER(2),Area=FILTER(N)) | Amount: 2, Area: N | EB');
        CheckView('   ORDER(Ascending,Descending)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Code) ORDER(Descending) WHERE(Amount=FILTER(2),Area=FILTER(N)) | Amount: 2, Area: N | EB');
        CheckView('   ORDER(Ascending,Descending) SORTING(Region)', 'VERSION(1) SORTING(Area,Code) ORDER(Ascending,Descending) |  | EDBFCA');
        CheckView('   ORDER(Ascending,Descending) SORTING(Amount)', 'DB:Ok: The number of ascending/descending specifications in the ORDER clause must either be 1 or the same as number of fields specified in the SORTING clause. | VERSION(1) SORTING(Amount,Area,Customer No.) ORDER(Descending) WHERE(Amount=FILTER(2),Area=FILTER(N)) | Amount: 2, Area: N | EB');
        Observer.Verify();
    end;
}
