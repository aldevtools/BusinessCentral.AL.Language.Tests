table 97937 "REC FNF Row 5"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 97938 "REC FNF Row 6"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 97939 "REC FNF Row 7"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 97927 "REC FNF Row 8"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 97928 "REC FNF Row 9"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 97929 "REC FNF Row 10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 97908 "REC FNF Row 11"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 97999 "REC FNF Row 11 List"
{
    PageType = List;
    SourceTable = "REC FNF Row 11";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Qty; Rec.Qty) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(1);
        Rec.SetRange(Qty, 3, 5);
        Rec.FilterGroup(0);
    end;
}

codeunit 97926 "REC FNF Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    var
        Row1: Record "LT QD MW Sub Row";
        Row2: Record "LT QF MW Plain Row";
        Row3: Record "REC FNG Row 3";
        Row4: Record "REC FNG Row 4";
        Row5: Record "REC FNF Row 5";
        Row6: Record "REC FNF Row 6";
        Row7: Record "REC FNF Row 7";
        Row8: Record "REC FNF Row 8";
        Row9: Record "REC FNF Row 9";
        Row10: Record "REC FNF Row 10";
        Row11: Record "REC FNF Row 11";
    begin
        Cleanup.Initialize();
        Row1.DeleteAll();
        Row2.DeleteAll();
        Row3.DeleteAll();
        Row4.DeleteAll();
        Row5.DeleteAll();
        Row6.DeleteAll();
        Row7.DeleteAll();
        Row8.DeleteAll();
        Row9.DeleteAll();
        Row10.DeleteAll();
        Row11.DeleteAll();
    end;

    [Test]
    procedure FieldNo_SetRangeInGroup1ByAnother_ReturnsFieldNumbers()
    var
        Setter: Record "LT QD MW Sub Row";
        Fresh: Record "LT QD MW Sub Row";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetRange(Qty, 3, 5);
        Setter.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Assert.AreEqual(1, Setter.FieldNo(Id), 'setter Id');
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');

        Fresh.FilterGroup(1);
        Assert.AreEqual('3..5', Fresh.GetFilter(Qty), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        Setter.FilterGroup(1);
        Assert.AreEqual('3..5', Setter.GetFilter(Qty), 'setter GetFilter');
        Setter.FilterGroup(0);
    end;

    [Test]
    procedure FieldNo_SetViewInGroup1ByAnother_ReturnsFieldNumbers()
    var
        Setter: Record "LT QF MW Plain Row";
        Fresh: Record "LT QF MW Plain Row";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetView('WHERE(Qty=FILTER(>=3))');
        Setter.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Assert.AreEqual(1, Setter.FieldNo(Id), 'setter Id');
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');

        Fresh.FilterGroup(1);
        Assert.AreEqual('>=3', Fresh.GetFilter(Qty), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        Setter.FilterGroup(1);
        Assert.AreEqual('>=3', Setter.GetFilter(Qty), 'setter GetFilter');
        Setter.FilterGroup(0);
    end;

    [Test]
    procedure FieldNo_KeyFieldSetFilterInGroup1ByAnother_ReturnsFieldNumbers()
    var
        Setter: Record "REC FNG Row 3";
        Fresh: Record "REC FNG Row 3";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetFilter(Id, '>=3');
        Setter.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Assert.AreEqual(1, Setter.FieldNo(Id), 'setter Id');
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');

        Fresh.FilterGroup(1);
        Assert.AreEqual('>=3', Fresh.GetFilter(Id), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        Setter.FilterGroup(1);
        Assert.AreEqual('>=3', Setter.GetFilter(Id), 'setter GetFilter');
        Setter.FilterGroup(0);
    end;

    [Test]
    procedure FieldNo_KeyFieldSetRangeInGroup1ByAnother_ReturnsFieldNumbers()
    var
        Setter: Record "REC FNG Row 4";
        Fresh: Record "REC FNG Row 4";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetRange(Id, 3, 5);
        Setter.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Assert.AreEqual(1, Setter.FieldNo(Id), 'setter Id');
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');

        Fresh.FilterGroup(1);
        Assert.AreEqual('3..5', Fresh.GetFilter(Id), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        Setter.FilterGroup(1);
        Assert.AreEqual('3..5', Setter.GetFilter(Id), 'setter GetFilter');
        Setter.FilterGroup(0);
    end;

    [Test]
    procedure FieldNo_KeyFieldSetViewInGroup1ByAnother_ReturnsFieldNumbers()
    var
        Setter: Record "REC FNF Row 5";
        Fresh: Record "REC FNF Row 5";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetView('WHERE(Id=FILTER(>=3))');
        Setter.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Assert.AreEqual(1, Setter.FieldNo(Id), 'setter Id');
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');

        Fresh.FilterGroup(1);
        Assert.AreEqual('>=3', Fresh.GetFilter(Id), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        Setter.FilterGroup(1);
        Assert.AreEqual('>=3', Setter.GetFilter(Id), 'setter GetFilter');
        Setter.FilterGroup(0);
    end;

    [Test]
    procedure FieldNo_Group2NextToGroup1ByAnother_ReturnsFieldNumbers()
    var
        Setter: Record "REC FNF Row 6";
        Fresh: Record "REC FNF Row 6";
    begin
        Initialize();
        Setter.FilterGroup(2);
        Setter.SetFilter(Id, '>0');
        Setter.FilterGroup(1);
        Setter.SetFilter(Qty, '>=3');
        Setter.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Assert.AreEqual(1, Setter.FieldNo(Id), 'setter Id');
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');

        Fresh.FilterGroup(1);
        Assert.AreEqual('>=3', Fresh.GetFilter(Qty), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        Setter.FilterGroup(1);
        Assert.AreEqual('>=3', Setter.GetFilter(Qty), 'setter GetFilter');
        Setter.FilterGroup(0);
    end;

    [Test]
    procedure FieldNo_TwoFieldsInGroup1ByAnother_ReturnsFieldNumbers()
    var
        Setter: Record "REC FNF Row 7";
        Fresh: Record "REC FNF Row 7";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetFilter(Qty, '>=3');
        Setter.SetRange(Id, 1, 9);
        Setter.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Assert.AreEqual(1, Setter.FieldNo(Id), 'setter Id');
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');

        Fresh.FilterGroup(1);
        Assert.AreEqual('>=3', Fresh.GetFilter(Qty), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        Setter.FilterGroup(1);
        Assert.AreEqual('>=3', Setter.GetFilter(Qty), 'setter GetFilter');
        Setter.FilterGroup(0);
        Fresh.FilterGroup(1);
        Assert.AreEqual('1..9', Fresh.GetFilter(Id), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        Setter.FilterGroup(1);
        Assert.AreEqual('1..9', Setter.GetFilter(Id), 'setter GetFilter');
        Setter.FilterGroup(0);
    end;

    [Test]
    procedure FieldNo_RecordRefFieldRefSetRangeInGroup1_ReturnsFieldNumbers()
    var
        RecRef: RecordRef;
        FRef: FieldRef;
        Fresh: Record "REC FNF Row 8";
    begin
        Initialize();
        RecRef.Open(Database::"REC FNF Row 8");
        RecRef.FilterGroup(1);
        FRef := RecRef.Field(2);
        FRef.SetRange(3, 5);
        RecRef.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Fresh.FilterGroup(1);
        Assert.AreEqual('3..5', Fresh.GetFilter(Qty), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        RecRef.Close();
    end;

    [Test]
    procedure FieldNo_RecordRefSetViewInGroup1_ReturnsFieldNumbers()
    var
        RecRef: RecordRef;
        Fresh: Record "REC FNF Row 9";
    begin
        Initialize();
        RecRef.Open(Database::"REC FNF Row 9");
        RecRef.FilterGroup(1);
        RecRef.SetView('WHERE(Qty=FILTER(>=3))');
        RecRef.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Fresh.FilterGroup(1);
        Assert.AreEqual('>=3', Fresh.GetFilter(Qty), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        RecRef.Close();
    end;

    [Test]
    procedure FieldNo_TemporaryRecordSetRangeInGroup1_ReturnsFieldNumbers()
    var
        Temp: Record "REC FNF Row 10" temporary;
        Fresh: Record "REC FNF Row 10";
    begin
        Initialize();
        Temp.FilterGroup(1);
        Temp.SetRange(Qty, 3, 5);
        Temp.FilterGroup(0);
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Assert.AreEqual(1, Temp.FieldNo(Id), 'temporary Id');
        Assert.AreEqual(2, Temp.FieldNo(Qty), 'temporary Qty');
        Fresh.FilterGroup(1);
        Assert.AreEqual('3..5', Fresh.GetFilter(Qty), 'fresh GetFilter');
        Fresh.FilterGroup(0);
        Temp.FilterGroup(1);
        Assert.AreEqual('3..5', Temp.GetFilter(Qty), 'temporary GetFilter');
        Temp.FilterGroup(0);
    end;

    [Test]
    procedure FieldNo_PageRecSetRangeInOnOpenPageGroup1_ReturnsFieldNumbers()
    var
        Rows: TestPage "REC FNF Row 11 List";
        Fresh: Record "REC FNF Row 11";
    begin
        Initialize();
        Rows.OpenView();
        Rows.Close();
        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Fresh.FilterGroup(1);
        Assert.AreEqual('3..5', Fresh.GetFilter(Qty), 'fresh GetFilter');
        Fresh.FilterGroup(0);
    end;
}
