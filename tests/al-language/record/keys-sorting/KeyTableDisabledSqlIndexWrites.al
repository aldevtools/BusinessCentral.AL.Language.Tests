// Pins the writes that repeat the values of a key with "Unique = true" and "Enabled = false" that also declares SQLIndex
// (AL Runner issues 11181 and 8583): a stored record accepts them, a temporary record refuses them, as for the same key
// without SQLIndex.
// Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// local object: the tests write to the tables declared here.

table 83326 "LT Key SqlIdx Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(U; A) { Unique = true; Enabled = false; SQLIndex = A; }
    }
}

table 83327 "LT Key SqlIdx Two"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(U; A, B) { Unique = true; Enabled = false; SQLIndex = B, A; SumIndexFields = B; }
    }
}

table 83328 "LT Key SqlIdx Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(U; A) { Unique = true; Enabled = false; SQLIndex = B; MaintainSQLIndex = false; }
    }
}

codeunit 83303 "LT Key SqlIndex Writes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Own_StoredWritesRepeatTheValues()
    var
        Rec: Record "LT Key SqlIdx Own";
    begin
        Rec.DeleteAll();
        Rec."Entry No." := 1;
        Rec.A := 7;
        Rec.B := 7;
        Rec.Insert();
        Rec."Entry No." := 2;
        Assert.IsTrue(Rec.Insert(), 'Insert');
        Rec."Entry No." := 3;
        Rec.A := 8;
        Rec.B := 8;
        Rec.Insert();
        Rec.A := 7;
        Rec.B := 7;
        Assert.IsTrue(Rec.Modify(), 'Modify');
        Assert.IsTrue(Rec.Rename(4), 'Rename');
        Rec.Reset();
        Rec.ModifyAll(A, 7);
        Rec.SetRange(A, 7);
        Assert.AreEqual(3, Rec.Count(), 'rows with the same value');
    end;

    [Test]
    procedure Own_TemporaryInsertRefusesTheValues()
    var
        Rec: Record "LT Key SqlIdx Own" temporary;
    begin
        Rec."Entry No." := 1;
        Rec.A := 7;
        Rec.B := 7;
        Rec.Insert();
        Rec."Entry No." := 2;
        Assert.IsFalse(Rec.Insert(), 'Insert');
        Assert.AreEqual(1, Rec.Count(), 'rows');
    end;

    [Test]
    procedure Two_StoredWritesRepeatTheValues()
    var
        Rec: Record "LT Key SqlIdx Two";
    begin
        Rec.DeleteAll();
        Rec."Entry No." := 1;
        Rec.A := 7;
        Rec.B := 7;
        Rec.Insert();
        Rec."Entry No." := 2;
        Assert.IsTrue(Rec.Insert(), 'Insert');
        Rec."Entry No." := 3;
        Rec.A := 8;
        Rec.B := 8;
        Rec.Insert();
        Rec.A := 7;
        Rec.B := 7;
        Assert.IsTrue(Rec.Modify(), 'Modify');
        Assert.IsTrue(Rec.Rename(4), 'Rename');
        Rec.Reset();
        Rec.ModifyAll(A, 7);
        Rec.SetRange(A, 7);
        Assert.AreEqual(3, Rec.Count(), 'rows with the same value');
    end;

    [Test]
    procedure Two_TemporaryInsertRefusesTheValues()
    var
        Rec: Record "LT Key SqlIdx Two" temporary;
    begin
        Rec."Entry No." := 1;
        Rec.A := 7;
        Rec.B := 7;
        Rec.Insert();
        Rec."Entry No." := 2;
        Assert.IsFalse(Rec.Insert(), 'Insert');
        Assert.AreEqual(1, Rec.Count(), 'rows');
    end;

    [Test]
    procedure Other_StoredWritesRepeatTheValues()
    var
        Rec: Record "LT Key SqlIdx Other";
    begin
        Rec.DeleteAll();
        Rec."Entry No." := 1;
        Rec.A := 7;
        Rec.B := 7;
        Rec.Insert();
        Rec."Entry No." := 2;
        Assert.IsTrue(Rec.Insert(), 'Insert');
        Rec."Entry No." := 3;
        Rec.A := 8;
        Rec.B := 8;
        Rec.Insert();
        Rec.A := 7;
        Rec.B := 7;
        Assert.IsTrue(Rec.Modify(), 'Modify');
        Assert.IsTrue(Rec.Rename(4), 'Rename');
        Rec.Reset();
        Rec.ModifyAll(A, 7);
        Rec.SetRange(A, 7);
        Assert.AreEqual(3, Rec.Count(), 'rows with the same value');
    end;

    [Test]
    procedure Other_TemporaryInsertRefusesTheValues()
    var
        Rec: Record "LT Key SqlIdx Other" temporary;
    begin
        Rec."Entry No." := 1;
        Rec.A := 7;
        Rec.B := 7;
        Rec.Insert();
        Rec."Entry No." := 2;
        Assert.IsFalse(Rec.Insert(), 'Insert');
        Assert.AreEqual(1, Rec.Count(), 'rows');
    end;
}
