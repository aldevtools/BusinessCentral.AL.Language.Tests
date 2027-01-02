// Mark and MarkedOnly in CalcSums, FieldRef.CalcSum, Truncate and ModifyAll, and what RecordRef.SetTable, CopyFilters and
// SetView do with the marks of the target (al-runner issues 12343 and 12344).
table 94760 "LT Marks Sum Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Amount; Decimal) { }
        field(3; Peers; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT Marks Sum Row" where("No." = field("No.")));
        }
    }

    keys
    {
        key(PK; "No.") { SumIndexFields = Amount; }
    }
}

codeunit 94761 "LT Marks CalcSums"
{
    Subtype = Test;

    [Test]
    procedure Sum_NoMarks()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        Check('count=3 sum=123', Sum(Row));
    end;

    [Test]
    procedure Sum_OneMarked_MarkedOnly()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 2);
        Row.MarkedOnly(true);
        Check('count=1 sum=20', Sum(Row));
    end;

    [Test]
    procedure Sum_TwoMarked_MarkedOnly()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 2);
        MarkRow(Row, 3);
        Row.MarkedOnly(true);
        Check('count=2 sum=23', Sum(Row));
    end;

    [Test]
    procedure Sum_NoneMarked_MarkedOnly()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        Row.MarkedOnly(true);
        Check('count=0 sum=0', Sum(Row));
    end;

    [Test]
    procedure Sum_Marked_MarkedOnlyOff()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 2);
        Check('count=3 sum=123', Sum(Row));
    end;

    [Test]
    procedure Sum_MarkedOnly_AndFilter()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 1);
        MarkRow(Row, 2);
        Row.MarkedOnly(true);
        Row.SetRange("No.", 2, 3);
        Check('count=1 sum=20', Sum(Row));
    end;

    [Test]
    procedure Sum_MarkedOnly_FlowFieldFilter()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 2);
        Row.MarkedOnly(true);
        Row.SetFilter(Peers, '>0');
        Check('count=1 sum=20', Sum(Row));
    end;

    [Test]
    procedure Sum_MarkedOnly_Temporary()
    var
        Row: Record "LT Marks Sum Row" temporary;
    begin
        SeedInto(Row);
        MarkRow(Row, 3);
        Row.MarkedOnly(true);
        Check('count=1 sum=3', Sum(Row));
    end;

    [Test]
    procedure Sum_MarkedOnly_MarkedRowDeleted()
    var
        Row: Record "LT Marks Sum Row";
        Other: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 2);
        MarkRow(Row, 3);
        Row.MarkedOnly(true);
        Other.Get(2);
        Other.Delete();
        Check('count=1 sum=3', Sum(Row));
    end;

    [Test]
    procedure Sum_FieldRef_MarksFromRecord()
    var
        Row: Record "LT Marks Sum Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Seed();
        MarkRow(Row, 2);
        Row.MarkedOnly(true);
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(2);
        FldRef.CalcSum();
        Check('20', Format(FldRef.Value));
    end;

    [Test]
    procedure Sum_FieldRef_MarksOnRecordRef()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Seed();
        RecRef.Open(Database::"LT Marks Sum Row");
        RecRef.FindLast();
        RecRef.Mark(true);
        RecRef.MarkedOnly(true);
        FldRef := RecRef.Field(2);
        FldRef.CalcSum();
        Check('3', Format(FldRef.Value));
    end;

    [Test]
    procedure ModifyAll_MarkedOnly()
    var
        Row: Record "LT Marks Sum Row";
        All: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 2);
        Row.MarkedOnly(true);
        Row.ModifyAll(Amount, 7);
        All.CalcSums(Amount);
        Check('110', Format(All.Amount));
    end;

    [Test]
    procedure Truncate_NoMarkedOnly_WithMarks()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 2);
        Row.Truncate();
        Check('left=', Left());
    end;

    [Test]
    procedure Truncate_OneMarked_MarkedOnly()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 2);
        Row.MarkedOnly(true);
        Row.Truncate();
        Check('left=1 3 ', Left());
    end;

    [Test]
    procedure Truncate_NoneMarked_MarkedOnly()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        Row.MarkedOnly(true);
        Row.Truncate();
        Check('left=1 2 3 ', Left());
    end;

    [Test]
    procedure Truncate_MarkedOnly_AndFilter()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkRow(Row, 1);
        MarkRow(Row, 2);
        Row.MarkedOnly(true);
        Row.SetRange("No.", 2, 3);
        Row.Truncate();
        Check('left=1 3 ', Left());
    end;

    local procedure Seed()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Row.DeleteAll();
        SeedInto(Row);
    end;

    local procedure SeedInto(var Row: Record "LT Marks Sum Row")
    begin
        AddRow(Row, 1, 100);
        AddRow(Row, 2, 20);
        AddRow(Row, 3, 3);
        Row.Reset();
    end;

    local procedure AddRow(var Row: Record "LT Marks Sum Row"; No: Integer; Amount: Decimal)
    begin
        Row.Init();
        Row."No." := No;
        Row.Amount := Amount;
        Row.Insert();
    end;

    local procedure MarkRow(var Row: Record "LT Marks Sum Row"; No: Integer)
    begin
        Row.Get(No);
        Row.Mark(true);
    end;

    local procedure Sum(var Row: Record "LT Marks Sum Row"): Text
    var
        N: Integer;
    begin
        N := Row.Count();
        Row.Amount := 999;
        Row.CalcSums(Amount);
        exit(StrSubstNo('count=%1 sum=%2', N, Row.Amount));
    end;

    local procedure Left() Result: Text
    var
        Row: Record "LT Marks Sum Row";
    begin
        Result := 'left=';
        if Row.FindSet() then
            repeat
                Result += Format(Row."No.") + ' ';
            until Row.Next() = 0;
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 94762 "LT Marks SetTable"
{
    Subtype = Test;

    [Test]
    procedure SetTable_MarksFromRecord()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        MarkOneAndThree(Source);
        Source.MarkedOnly(true);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target);
        Check('only=Yes view=1m 3m all=1m 2 3m ', State(Target));
    end;

    [Test]
    procedure SetTable_MarksOnRecordRef()
    var
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        RecRef.Open(Database::"LT Marks Sum Row");
        RecRef.FindFirst();
        RecRef.Mark(true);
        RecRef.FindLast();
        RecRef.Mark(true);
        RecRef.MarkedOnly(true);
        RecRef.SetTable(Target);
        Check('only=Yes view=1m 3m all=1m 2 3m ', State(Target));
    end;

    [Test]
    procedure SetTable_MarkedOnlyOff()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        MarkOneAndThree(Source);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target);
        Check('only=No view=1m 2 3m all=1m 2 3m ', State(Target));
    end;

    [Test]
    procedure SetTable_UnmarkedSource_MarkedTarget()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        Target.Get(2);
        Target.Mark(true);
        Target.MarkedOnly(true);
        Source.FindFirst();
        RecRef.GetTable(Source);
        RecRef.SetTable(Target);
        Check('only=No view=1 2 3 all=1 2 3 ', State(Target));
    end;

    [Test]
    procedure SetTable_OpenedRecordRef_MarkedTarget()
    var
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        Target.Get(2);
        Target.Mark(true);
        RecRef.Open(Database::"LT Marks Sum Row");
        RecRef.FindFirst();
        RecRef.SetTable(Target);
        Check('only=No view=1 2 3 all=1 2 3 ', State(Target));
    end;

    [Test]
    procedure SetTable_OtherMarks_Replaced()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        Source.Get(1);
        Source.Mark(true);
        Target.Get(2);
        Target.Mark(true);
        Target.MarkedOnly(true);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target);
        Check('only=No view=1m 2 3 all=1m 2 3 ', State(Target));
    end;

    [Test]
    procedure SetTable_MarkedOnly_NoMarks()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        Source.MarkedOnly(true);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target);
        Check('only=Yes view= all=1 2 3 ', State(Target));
    end;

    [Test]
    procedure SetTable_ShareTableFalse()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        MarkOneAndThree(Source);
        Source.MarkedOnly(true);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target, false);
        Check('only=Yes view=1m 3m all=1m 2 3m ', State(Target));
    end;

    [Test]
    procedure SetTable_TemporaryToTemporary()
    var
        Source: Record "LT Marks Sum Row" temporary;
        Target: Record "LT Marks Sum Row" temporary;
        RecRef: RecordRef;
    begin
        SeedInto(Source);
        SeedInto(Target);
        MarkOneAndThree(Source);
        Source.MarkedOnly(true);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target);
        Check('only=Yes view=1m 3m all=1m 2 3m ', State(Target));
    end;

    [Test]
    procedure SetTable_TemporaryShared()
    var
        Source: Record "LT Marks Sum Row" temporary;
        Target: Record "LT Marks Sum Row" temporary;
        RecRef: RecordRef;
    begin
        SeedInto(Source);
        MarkOneAndThree(Source);
        Source.MarkedOnly(true);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target, true);
        Check('only=Yes view=1m 3m all=1m 2 3m ', State(Target));
    end;

    [Test]
    procedure SetTable_TemporaryToPermanent()
    var
        Source: Record "LT Marks Sum Row" temporary;
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        SeedInto(Source);
        MarkOneAndThree(Source);
        Source.MarkedOnly(true);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target);
        Check('only=Yes view=1m 3m all=1m 2 3m ', State(Target));
    end;

    [Test]
    procedure SetTable_PermanentToTemporary()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row" temporary;
        RecRef: RecordRef;
    begin
        Seed();
        SeedInto(Target);
        MarkOneAndThree(Source);
        Source.MarkedOnly(true);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target);
        Check('only=Yes view=1m 3m all=1m 2 3m ', State(Target));
    end;

    [Test]
    procedure SetTable_MarksAreACopy()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
    begin
        Seed();
        MarkOneAndThree(Source);
        RecRef.GetTable(Source);
        RecRef.SetTable(Target);
        Target.Get(2);
        Target.Mark(true);
        RecRef.MarkedOnly(true);
        Check('2', Format(RecRef.Count()));
        RecRef.FindFirst();
        RecRef.Mark(false);
        Check('only=No view=1m 2m 3m all=1m 2m 3m ', State(Target));
    end;

    [Test]
    procedure SetTable_IntoVariant()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
        RecRef: RecordRef;
        Again: RecordRef;
        Held: Variant;
    begin
        Seed();
        MarkOneAndThree(Source);
        Source.MarkedOnly(true);
        RecRef.GetTable(Source);
        Held := Target;
        RecRef.SetTable(Held);
        Again.GetTable(Held);
        Check('only=Yes count=2', StrSubstNo('only=%1 count=%2', Again.MarkedOnly(), Again.Count()));
    end;

    [Test]
    procedure CopyFilters_KeepsTargetMarks()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkOneAndThree(Source);
        Source.MarkedOnly(true);
        Target.Get(2);
        Target.Mark(true);
        Target.CopyFilters(Source);
        Check('only=No view=1 2m 3 all=1 2m 3 ', State(Target));
    end;

    [Test]
    procedure SetView_KeepsTargetMarks()
    var
        Source: Record "LT Marks Sum Row";
        Target: Record "LT Marks Sum Row";
    begin
        Seed();
        MarkOneAndThree(Source);
        Source.MarkedOnly(true);
        Target.Get(2);
        Target.Mark(true);
        Target.MarkedOnly(true);
        Target.SetView(Source.GetView());
        Check('only=Yes view=2m all=1 2m 3 ', State(Target));
    end;

    local procedure Seed()
    var
        Row: Record "LT Marks Sum Row";
    begin
        Row.DeleteAll();
        SeedInto(Row);
    end;

    local procedure SeedInto(var Row: Record "LT Marks Sum Row")
    var
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Row.Init();
            Row."No." := I;
            Row.Amount := I * 10;
            Row.Insert();
        end;
        Row.Reset();
    end;

    local procedure MarkOneAndThree(var Row: Record "LT Marks Sum Row")
    begin
        Row.Get(1);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
    end;

    local procedure State(var Row: Record "LT Marks Sum Row") Result: Text
    var
        Only: Boolean;
    begin
        Only := Row.MarkedOnly();
        Result := StrSubstNo('only=%1 view=%2', Only, Rows(Row).TrimEnd());
        Row.MarkedOnly(false);
        Result += StrSubstNo(' all=%1', Rows(Row));
        Row.MarkedOnly(Only);
    end;

    local procedure Rows(var Row: Record "LT Marks Sum Row") Result: Text
    begin
        if Row.FindSet() then
            repeat
                Result += Format(Row."No.");
                if Row.Mark() then
                    Result += 'm';
                Result += ' ';
            until Row.Next() = 0;
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('Expected <%1>, got <%2>', Expected, Actual);
    end;
}
