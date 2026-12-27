// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160).
// Probe (an outside suite, issue 6924): Validate on a Sum FlowField when the CalcFormula source has no row for it: the inserted row,
// a const condition, a flow filter, source keys that are not one Integer field, Integer/BigInteger/Duration FlowFields, a temporary parent.
// BC versions: 27, 28, 29

table 70003 "WB6 Src"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Parent No."; Integer) { }
        field(3; Amount; Decimal) { }
        field(4; IntAmt; Integer) { }
        field(5; BigAmt; BigInteger) { }
        field(6; DurAmt; Duration) { }
        field(7; "Post Date"; Date) { }
        field(8; Kind; Code[10]) { }
        field(9; Note; Text[30]) { InitValue = 'init'; }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
    trigger OnInsert()
    var
        L: Record "WB6 Log";
    begin
        L.Msg := 'OnInsert e=' + Format("Entry No.") + ' a=' + Format(Amount, 0, 9);
        L.Insert();
    end;
}

table 70004 "WB6 Log"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Msg; Text[100]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 70005 "WB6 Src Big"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; BigInteger) { }
        field(2; "Parent No."; Integer) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 70006 "WB6 Src Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; "Parent No."; Integer) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 70008 "WB6 Src Guid"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Guid) { }
        field(2; "Parent No."; Integer) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 70009 "WB6 Src Auto"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Parent No."; Integer) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 70013 "WB6 Src Comp"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Parent No."; Integer) { }
        field(2; "Line No."; Integer) { }
        field(3; Amount; Decimal) { }
    }
    keys { key(PK; "Parent No.", "Line No.") { Clustered = true; } }
}

table 70014 "WB6 Src Comp2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Doc No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Parent No."; Integer) { }
        field(4; Amount; Decimal) { }
    }
    keys { key(PK; "Doc No.", "Line No.") { Clustered = true; } }
}

table 70015 "WB6 Parent"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(10; SumDec; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Src".Amount where("Parent No." = field("No."))); }
        field(11; NegSum; Decimal) { FieldClass = FlowField; CalcFormula = - sum("WB6 Src".Amount where("Parent No." = field("No."))); }
        field(12; SumInt; Integer) { FieldClass = FlowField; CalcFormula = sum("WB6 Src".IntAmt where("Parent No." = field("No."))); }
        field(13; SumBig; BigInteger) { FieldClass = FlowField; CalcFormula = sum("WB6 Src".BigAmt where("Parent No." = field("No."))); }
        field(14; SumDur; Duration) { FieldClass = FlowField; CalcFormula = sum("WB6 Src".DurAmt where("Parent No." = field("No."))); }
        field(15; SumConst; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Src".Amount where("Parent No." = field("No."), Kind = const('K'))); }
        field(16; SumDate; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Src".Amount where("Parent No." = field("No."), "Post Date" = field("Date Filter"))); }
        field(17; SumBigKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Src Big".Amount where("Parent No." = field("No."))); }
        field(18; SumCodeKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Src Code".Amount where("Parent No." = field("No."))); }
        field(19; SumGuidKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Src Guid".Amount where("Parent No." = field("No."))); }
        field(20; SumAutoKey; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Src Auto".Amount where("Parent No." = field("No."))); }
        field(21; SumComp; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Src Comp".Amount where("Parent No." = field("No."))); }
        field(22; SumComp2; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Src Comp2".Amount where("Parent No." = field("No."))); }
        field(30; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 70099 "WB6 Sum Validate Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(var P: Record "WB6 Parent")
    var
        Src: Record "WB6 Src";
        B: Record "WB6 Src Big";
        C: Record "WB6 Src Code";
        G: Record "WB6 Src Guid";
        A: Record "WB6 Src Auto";
        K: Record "WB6 Src Comp";
        K2: Record "WB6 Src Comp2";
        L: Record "WB6 Log";
    begin
        Src.DeleteAll(false);
        B.DeleteAll(false);
        C.DeleteAll(false);
        G.DeleteAll(false);
        A.DeleteAll(false);
        K.DeleteAll(false);
        K2.DeleteAll(false);
        L.DeleteAll(false);
        P.Reset();
        P.DeleteAll(false);
        P.Init();
        P."No." := 1;
        P.Insert(false);
    end;

    local procedure AddSrc(EntryNo: Integer; ParentNo: Integer; Amt: Decimal)
    var
        Src: Record "WB6 Src";
    begin
        Src.Init();
        Src."Entry No." := EntryNo;
        Src."Parent No." := ParentNo;
        Src.Amount := Amt;
        Src.Insert(false);
    end;

    local procedure Rows() Result: Text
    var
        S: Record "WB6 Src";
    begin
        Result := 'n=' + Format(S.Count());
        if S.FindSet() then
            repeat
                Result += ';' + Format(S."Entry No.") + '|' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9) + '|' + Format(S.IntAmt) + '|' + Format(S.BigAmt) + '|' + Format(S.DurAmt / 1, 0, 9) + '|' + Format(S."Post Date", 0, 9) + '|' + S.Kind + '|' + S.Note;
            until S.Next() = 0;
    end;

    local procedure Logs() Result: Text
    var
        L: Record "WB6 Log";
    begin
        Result := 'n=' + Format(L.Count());
        if L.FindSet() then
            repeat
                Result += ';' + L.Msg;
            until L.Next() = 0;
    end;

    [Test]
    procedure ValidateSum_EmptySource_Positive()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.Validate(SumDec, 7);
        Observer.Observe('value', Format(P.SumDec, 0, 9));
        P.CalcFields(SumDec);
        Observer.Observe('calc', Format(P.SumDec, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('calc', '7');
        Observer.Expect('src', 'n=1;1|1|7|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_Zero()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.Validate(SumDec, 0);
        Observer.Observe('value', Format(P.SumDec, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '0');
        Observer.Expect('src', 'n=0');
        Observer.Expect('log', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_Negative()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.Validate(SumDec, -3.5);
        Observer.Observe('value', Format(P.SumDec, 0, 9));
        P.CalcFields(SumDec);
        Observer.Observe('calc', Format(P.SumDec, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '-3.5');
        Observer.Expect('calc', '-3.5');
        Observer.Expect('src', 'n=1;1|1|-3.5|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=-3.5');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_TwiceThenDeleted()
    var
        P: Record "WB6 Parent";
        S: Record "WB6 Src";
    begin
        Initialize(P);
        P.Validate(SumDec, 7);
        P.Validate(SumDec, 10);
        Observer.Observe('two', Rows());
        S.DeleteAll(false);
        P.Validate(SumDec, 4);
        Observer.Observe('value', Format(P.SumDec, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('two', 'n=2;1|1|7|0|0|0|||init;2|1|3|0|0|0|||init');
        Observer.Expect('value', '4');
        Observer.Expect('src', 'n=1;1|1|4|0|0|0|||init');
        Observer.Expect('log', 'n=3;OnInsert e=1 a=7;OnInsert e=2 a=3;OnInsert e=1 a=4');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_NegatedSum()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.Validate(NegSum, 7);
        Observer.Observe('value', Format(P.NegSum, 0, 9));
        P.CalcFields(NegSum);
        Observer.Observe('calc', Format(P.NegSum, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('calc', '7');
        Observer.Expect('src', 'n=1;1|1|-7|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=-7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_ConstFilter()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.Validate(SumConst, 7);
        Observer.Observe('value', Format(P.SumConst, 0, 9));
        P.CalcFields(SumConst);
        Observer.Observe('calc', Format(P.SumConst, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('calc', '7');
        Observer.Expect('src', 'n=1;1|1|7|0|0|0||K|init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_FlowFilterUnset()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.Validate(SumDate, 7);
        Observer.Observe('value', Format(P.SumDate, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('src', 'n=1;1|1|7|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_FlowFilterValue()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.SetRange("Date Filter", 20260401D);
        P.Validate(SumDate, 7);
        Observer.Observe('value', Format(P.SumDate, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('src', 'n=1;1|1|7|0|0|0|2026-04-01||init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_FlowFilterRange()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.SetRange("Date Filter", 20260101D, 20260131D);
        P.Validate(SumDate, 7);
        Observer.Observe('value', Format(P.SumDate, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('src', 'n=1;1|1|7|0|0|0|2026-01-01||init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_ParentNotInserted()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.Init();
        P."No." := 5;
        P.Validate(SumDec, 7);
        Observer.Observe('value', Format(P.SumDec, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('src', 'n=1;1|5|7|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_TemporaryParent()
    var
        P: Record "WB6 Parent";
        T: Record "WB6 Parent" temporary;
    begin
        Initialize(P);
        T."No." := 5;
        T.Insert();
        T.Validate(SumDec, 7);
        Observer.Observe('value', Format(T.SumDec, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('src', 'n=0');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_FieldRef()
    var
        P: Record "WB6 Parent";
        R: RecordRef;
        F: FieldRef;
        D: Decimal;
    begin
        Initialize(P);
        R.GetTable(P);
        F := R.Field(P.FieldNo(SumDec));
        D := 7;
        F.Validate(D);
        Observer.Observe('value', Format(F.Value, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('src', 'n=1;1|1|7|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_RowsOutsideFilterOnly()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        AddSrc(1, 2, 10);
        AddSrc(2, 2, 20);
        P.Validate(SumDec, 7);
        Observer.Observe('value', Format(P.SumDec, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('src', 'n=3;1|2|10|0|0|0|||init;2|2|20|0|0|0|||init;3|1|7|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=3 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_RowsInsideAndOutside()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        AddSrc(1, 1, 10);
        AddSrc(2, 1, 20);
        AddSrc(3, 2, 20);
        P.Validate(SumDec, 7);
        Observer.Observe('value', Format(P.SumDec, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('src', 'n=4;1|1|10|0|0|0|||init;2|1|20|0|0|0|||init;3|2|20|0|0|0|||init;4|1|-23|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=4 a=-23');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_LastEntryNegative()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        AddSrc(-5, 2, 10);
        P.Validate(SumDec, 7);
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('src', 'n=2;-5|2|10|0|0|0|||init;-4|1|7|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=-4 a=7');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_BigIntegerKey()
    var
        P: Record "WB6 Parent";
        S: Record "WB6 Src Big";
        T: Text;
    begin
        Initialize(P);
        asserterror P.Validate(SumBigKey, 7);
        Observer.ObserveError('err');
        if S.FindSet() then
            repeat
                T += Format(S."Entry No.") + '|' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9) + ';';
            until S.Next() = 0;
        Observer.Observe('rows', T);
        Observer.Expect('err|text', 'The primary key in the WB6 Src Big table can contain only one field, and its type must be Integer.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    local procedure CodeRows() T: Text
    var
        S: Record "WB6 Src Code";
    begin
        if S.FindSet() then
            repeat
                T += '[' + S."Code" + ']|' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9) + ';';
            until S.Next() = 0;
    end;

    [Test]
    procedure ValidateSum_EmptySource_CodeKey()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        asserterror P.Validate(SumCodeKey, 7);
        Observer.ObserveError('err');
        Observer.Observe('rows', CodeRows());
        Observer.Expect('err|text', 'The primary key in the WB6 Src Code table can contain only one field, and its type must be Integer.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_RowPresent_CodeKey()
    var
        P: Record "WB6 Parent";
        S: Record "WB6 Src Code";
    begin
        Initialize(P);
        S."Code" := 'A9';
        S."Parent No." := 2;
        S.Insert();
        Commit();
        asserterror P.Validate(SumCodeKey, 7);
        Observer.ObserveError('err');
        Observer.Observe('rows', CodeRows());
        Observer.Expect('err|text', 'The primary key in the WB6 Src Code table can contain only one field, and its type must be Integer.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('rows', '[A9]|2|0;');
        Observer.Verify();
    end;

    local procedure GuidRows() T: Text
    var
        S: Record "WB6 Src Guid";
    begin
        if S.FindSet() then
            repeat
                T += 'null=' + Format(IsNullGuid(S.Id), 0, 9) + '|' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9) + ';';
            until S.Next() = 0;
    end;

    [Test]
    procedure ValidateSum_EmptySource_GuidKey()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        asserterror P.Validate(SumGuidKey, 7);
        Observer.ObserveError('err');
        Observer.Observe('rows', GuidRows());
        Observer.Expect('err|text', 'The primary key in the WB6 Src Guid table can contain only one field, and its type must be Integer.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_AutoIncrementKey()
    var
        P: Record "WB6 Parent";
        S: Record "WB6 Src Auto";
        T: Text;
        Prev: Integer;
    begin
        Initialize(P);
        P.Validate(SumAutoKey, 7);
        P.Validate(SumAutoKey, 10);
        if S.FindSet() then
            repeat
                T += 'gt=' + Format(S."Entry No." > Prev, 0, 9) + '|' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9) + ';';
                Prev := S."Entry No.";
            until S.Next() = 0;
        Observer.Observe('rows', T);
        Observer.Expect('rows', 'gt=true|1|7;gt=true|1|3;');
        Observer.Verify();
    end;

    local procedure CompRows() T: Text
    var
        S: Record "WB6 Src Comp";
    begin
        if S.FindSet() then
            repeat
                T += Format(S."Parent No.") + '|' + Format(S."Line No.") + '|' + Format(S.Amount, 0, 9) + ';';
            until S.Next() = 0;
    end;

    [Test]
    procedure ValidateSum_EmptySource_CompositeKeyFilteredFirst()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        asserterror P.Validate(SumComp, 7);
        Observer.ObserveError('err');
        Observer.Observe('rows', CompRows());
        Observer.Expect('err|text', 'The primary key in the WB6 Src Comp table can contain only one field, and its type must be Integer.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_RowsPresent_CompositeKey()
    var
        P: Record "WB6 Parent";
        S: Record "WB6 Src Comp";
    begin
        Initialize(P);
        S."Parent No." := 1;
        S."Line No." := 30;
        S.Amount := 1;
        S.Insert();
        S."Parent No." := 2;
        S."Line No." := 50;
        S.Insert();
        Commit();
        asserterror P.Validate(SumComp, 7);
        Observer.ObserveError('err');
        Observer.Observe('rows', CompRows());
        Observer.Expect('err|text', 'The primary key in the WB6 Src Comp table can contain only one field, and its type must be Integer.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('rows', '1|30|1;2|50|1;');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_BigIntegerFlowField()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        asserterror P.Validate(SumBig, 6000000000L);
        Observer.ObserveError('err');
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('err|text', 'The type of the SumBig FlowField in the WB6 Parent table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('src', 'n=0');
        Observer.Expect('log', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_RowPresent_IntegerFlowField()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        AddSrc(1, 1, 10);
        Commit();
        asserterror P.Validate(SumInt, 5);
        Observer.ObserveError('err');
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('err|text', 'The type of the SumInt FlowField in the WB6 Parent table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('src', 'n=1;1|1|10|0|0|0|||init');
        Observer.Expect('log', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_DurationFlowField()
    var
        P: Record "WB6 Parent";
        D: Duration;
    begin
        Initialize(P);
        D := 90000;
        asserterror P.Validate(SumDur, D);
        Observer.ObserveError('err');
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('err|text', 'The type of the SumDur FlowField in the WB6 Parent table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('src', 'n=1;1|1|10|0|0|0|||init');
        Observer.Expect('log', 'n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_CodeKey_NoRowNeeded()
    var
        P: Record "WB6 Parent";
    begin
        Initialize(P);
        P.Validate(SumCodeKey, 0);
        Observer.Observe('rows', CodeRows());
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_RowsPresent_TemporaryParent()
    var
        P: Record "WB6 Parent";
        T: Record "WB6 Parent" temporary;
    begin
        Initialize(P);
        AddSrc(1, 5, 10);
        T."No." := 5;
        T.Insert();
        T.Validate(SumDec, 7);
        Observer.Observe('value', Format(T.SumDec, 0, 9));
        T.CalcFields(SumDec);
        Observer.Observe('calc', Format(T.SumDec, 0, 9));
        Observer.Observe('src', Rows());
        Observer.Observe('log', Logs());
        Observer.Expect('value', '7');
        Observer.Expect('calc', '10');
        Observer.Expect('src', 'n=1;1|5|10|0|0|0|||init');
        Observer.Expect('log', 'n=1;OnInsert e=1 a=-3');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateSum_EmptySource_CompositeKeyUnfiltered()
    var
        P: Record "WB6 Parent";
        S: Record "WB6 Src Comp2";
        T: Text;
    begin
        Initialize(P);
        asserterror P.Validate(SumComp2, 7);
        Observer.ObserveError('err');
        if S.FindSet() then
            repeat
                T += '[' + S."Doc No." + ']|' + Format(S."Line No.") + '|' + Format(S."Parent No.") + '|' + Format(S.Amount, 0, 9) + ';';
            until S.Next() = 0;
        Observer.Observe('rows', T);
        Observer.Expect('err|text', 'The primary key in the WB6 Src Comp2 table can contain only one field, and its type must be Integer.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;
}
