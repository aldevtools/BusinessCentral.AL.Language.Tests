// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects 97911-97916 (REC FNG Row 1 to 5, REC FNG Metadata)
// Probe: from an al-runner report: FieldNo of a record while another variable of the same table holds a filter in filter group 1
//   (the global group). The runner refused FieldNo there; the question is whether BC's answer depends on the group at all.
// Area: Record.FieldNo(Field) on a table whose filter group 1 another variable set.
//   - a fresh variable of the table, two fields;
//   - the variable that set the filter, in its filter group 0 and while its current group is 1;
//   - after another variable took the filter back;
//   - a temporary record of the table, and a record handed by var to a procedure;
//   - neighbors in the same state, measured only: TableName, TableCaption, FieldCaption, FieldName.
// local object: a filter in group 1 stays on the table for the session (types/text-code-char/P145PageRunView.al, record/filters/
//   FilterGroupOtherVariable.al), so each test has its own table.
// BC versions: 27, 28, 29 (all five tests passed on local 27, 28 and 29 containers; the corpus CI measures them again)

table 97911 "REC FNG Row 1"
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

table 97912 "REC FNG Row 2"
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

table 97913 "REC FNG Row 3"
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

table 97914 "REC FNG Row 4"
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

table 97915 "REC FNG Row 5"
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

codeunit 97916 "REC FNG Metadata"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure FieldNoOfQty(var Row: Record "REC FNG Row 4"): Integer
    begin
        exit(Row.FieldNo(Qty));
    end;

    local procedure Initialize()
    var
        Row1: Record "REC FNG Row 1";
        Row2: Record "REC FNG Row 2";
        Row3: Record "REC FNG Row 3";
        Row4: Record "REC FNG Row 4";
        Row5: Record "REC FNG Row 5";
    begin
        Cleanup.Initialize();
        Row1.DeleteAll();
        Row2.DeleteAll();
        Row3.DeleteAll();
        Row4.DeleteAll();
        Row5.DeleteAll();
    end;

    [Test]
    procedure FieldNo_FreshVariable_FilterInGroup1ByAnother()
    var
        Setter: Record "REC FNG Row 1";
        Fresh: Record "REC FNG Row 1";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetFilter(Qty, '>=3');
        Setter.FilterGroup(0);

        Assert.AreEqual(1, Fresh.FieldNo(Id), 'Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'Qty');
    end;

    [Test]
    procedure FieldNo_Setter_Group0AndGroup1()
    var
        Setter: Record "REC FNG Row 2";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetFilter(Qty, '>=3');
        Setter.FilterGroup(0);

        Assert.AreEqual(2, Setter.FieldNo(Qty), 'group 0');
        Setter.FilterGroup(1);
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'group 1');
        Setter.FilterGroup(0);
    end;

    [Test]
    procedure FieldNo_AfterFilterTakenBack()
    var
        Setter: Record "REC FNG Row 3";
        Taker: Record "REC FNG Row 3";
        Fresh: Record "REC FNG Row 3";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetFilter(Qty, '>=3');
        Setter.FilterGroup(0);
        Taker.FilterGroup(1);
        Taker.SetRange(Qty);
        Taker.FilterGroup(0);

        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh');
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter');
    end;

    [Test]
    procedure FieldNo_TemporaryAndByVarRecord()
    var
        Setter: Record "REC FNG Row 4";
        Temp: Record "REC FNG Row 4" temporary;
        Fresh: Record "REC FNG Row 4";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetFilter(Qty, '>=3');
        Setter.FilterGroup(0);

        Assert.AreEqual(2, Temp.FieldNo(Qty), 'temporary');
        Assert.AreEqual(2, FieldNoOfQty(Fresh), 'var parameter, fresh');
        Assert.AreEqual(2, FieldNoOfQty(Setter), 'var parameter, setter');
        Assert.AreEqual(2, FieldNoOfQty(Temp), 'var parameter, temporary');
    end;

    [Test]
    procedure Metadata_NeighborsInSameState()
    var
        Setter: Record "REC FNG Row 5";
        Fresh: Record "REC FNG Row 5";
    begin
        Initialize();
        Setter.FilterGroup(1);
        Setter.SetFilter(Qty, '>=3');
        Setter.FilterGroup(0);

        Assert.AreEqual('REC FNG Row 5', Fresh.TableName(), 'TableName');
        Assert.AreEqual('REC FNG Row 5', Fresh.TableCaption(), 'TableCaption');
        Assert.AreEqual('Qty', Fresh.FieldCaption(Qty), 'FieldCaption');
        Assert.AreEqual('Qty', Fresh.FieldName(Qty), 'FieldName');
    end;
}
