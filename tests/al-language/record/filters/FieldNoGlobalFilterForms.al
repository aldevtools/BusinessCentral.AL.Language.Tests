// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects 97926 (REC FNF Forms), 97933-97939, 97927-97929, 97908 (REC FNF Row 1 to 11), 97999 (REC FNF Row 11 List)
// Probe: follow-up of FieldNoGlobalFilter.al, which measured one filter form (SetFilter on a non-key Integer field in group 1).
//   The question is whether FieldNo of a fresh variable also ignores the other filter forms another variable holds in group 1.
// Area: Record.FieldNo(Field) on a table whose filter group 1 another variable set with:
//   - SetRange on a non-key field;
//   - SetView on a non-key field;
//   - SetFilter, SetRange and SetView on the key field;
//   - a group 2 filter next to a group 1 filter;
//   - filters on two fields in group 1;
//   - a RecordRef setter (FieldRef.SetRange, RecordRef.SetView), a temporary Record setter, and Rec in a page OnOpenPage.
//   Every cell also reads GetFilter in group 1 on the fresh variable and on the setter, so the held filter is shown to exist.
// Facts: in every cell FieldNo(Id) is 1 and FieldNo(Qty) is 2 on the fresh variable and on the setter, and in group 1
//   GetFilter on both returns the filter the setter set (for example '3..5', '>=3'); group 0 stays empty.
// local object: a filter in group 1 stays on the table for the session (record/filters/FieldNoGlobalFilter.al,
//   FilterGroupOtherVariable.al), so each test has its own table.
// BC versions: 27, 28, 29 (all eleven tests passed on local 27.5, 28.5 and 29.1 containers; the corpus CI measures 27.5, 28.5 and 29.0)
table 97933 "REC FNF Row 1"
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

table 97934 "REC FNF Row 2"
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

table 97935 "REC FNF Row 3"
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

table 97936 "REC FNF Row 4"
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
        Row1: Record "REC FNF Row 1";
        Row2: Record "REC FNF Row 2";
        Row3: Record "REC FNF Row 3";
        Row4: Record "REC FNF Row 4";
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
        Setter: Record "REC FNF Row 1";
        Fresh: Record "REC FNF Row 1";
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
        Setter: Record "REC FNF Row 2";
        Fresh: Record "REC FNF Row 2";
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
        Setter: Record "REC FNF Row 3";
        Fresh: Record "REC FNF Row 3";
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
        Setter: Record "REC FNF Row 4";
        Fresh: Record "REC FNF Row 4";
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
