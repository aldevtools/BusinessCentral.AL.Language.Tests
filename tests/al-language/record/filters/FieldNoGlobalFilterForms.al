// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects 97950-97955 (REC FNF Row 1 to 5, REC FNF Forms)
// Probe: follow-up of FieldNoGlobalFilter.al, which measured one filter form (SetFilter on a non-key Integer field in group 1).
//   The question is whether FieldNo of a fresh variable also ignores the other filter forms another variable holds in group 1.
// Area: Record.FieldNo(Field) on a table whose filter group 1 another variable set with:
//   - SetRange on a non-key field;
//   - SetView on a non-key field;
//   - SetFilter on the key field;
//   - SetRange on the key field;
//   - a group 2 filter next to a group 1 filter, and filters on two fields in group 1.
// Facts: FieldNo returns the field number (Id 1, Qty 2) in every cell, for the fresh variable and for the setter; no form changes it.
// local object: a filter in group 1 stays on the table for the session (record/filters/FieldNoGlobalFilter.al,
//   FilterGroupOtherVariable.al), so each test has its own table.
// BC versions: 27, 28, 29 (all five tests passed on local 27, 28 and 29 containers; the corpus CI measures them again)

table 97950 "REC FNF Row 1"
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

table 97951 "REC FNF Row 2"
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

table 97952 "REC FNF Row 3"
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

table 97953 "REC FNF Row 4"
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

table 97954 "REC FNF Row 5"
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

codeunit 97955 "REC FNF Forms"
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
    begin
        Cleanup.Initialize();
        Row1.DeleteAll();
        Row2.DeleteAll();
        Row3.DeleteAll();
        Row4.DeleteAll();
        Row5.DeleteAll();
    end;

    [Test]
    procedure FieldNo_FreshVariable_SetRangeInGroup1ByAnother()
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
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');
    end;

    [Test]
    procedure FieldNo_FreshVariable_SetViewInGroup1ByAnother()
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
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');
    end;

    [Test]
    procedure FieldNo_FreshVariable_KeyFieldFilterInGroup1ByAnother()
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
    end;

    [Test]
    procedure FieldNo_FreshVariable_KeyFieldRangeInGroup1ByAnother()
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
    end;

    [Test]
    procedure FieldNo_FreshVariable_Group2NextToGroup1AndTwoFields()
    var
        Setter: Record "REC FNF Row 5";
        Fresh: Record "REC FNF Row 5";
    begin
        Initialize();
        Setter.FilterGroup(2);
        Setter.SetFilter(Id, '>0');
        Setter.FilterGroup(1);
        Setter.SetFilter(Qty, '>=3');
        Setter.SetRange(Id, 1, 9);
        Setter.FilterGroup(0);

        Assert.AreEqual(1, Fresh.FieldNo(Id), 'fresh Id');
        Assert.AreEqual(2, Fresh.FieldNo(Qty), 'fresh Qty');
        Assert.AreEqual(2, Setter.FieldNo(Qty), 'setter Qty');
    end;
}
