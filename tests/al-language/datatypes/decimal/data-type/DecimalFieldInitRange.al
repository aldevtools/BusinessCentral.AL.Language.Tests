// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-initvalue-property
// Scope: in-scope
// Fixtures used: Assert; own tables 68451-68456, test codeunit 68457
// Facts: an InitValue at the Decimal field range limit (999,999,999,999,999.99) is taken by Init. An InitValue past the range compiles;
//   Init succeeds, and the first read of the field (also by Insert) raises an Evaluate error that quotes the InitValue text. Validate of a value past the range
//   raises the range error also on a field with MaxValue or MinValue, which Validate from AL code does not check by itself. Tracks al-runner issue 9414.
// BC versions: 27, 28, 29

// local object: a Decimal field with this InitValue is the declaration under test
table 68451 "DEC InitRange Limit Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; AtMax; Decimal) { InitValue = 999999999999999.99; }
        field(3; AtMin; Decimal) { InitValue = -999999999999999.99; }
        field(4; Whole; Decimal) { InitValue = 999999999999999.0; }
        field(5; NoPlaces; Decimal) { InitValue = 999999999999999.99; DecimalPlaces = 0 : 0; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: a Decimal field with this InitValue is the declaration under test
table 68452 "DEC InitRange Above Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Decimal) { InitValue = 1000000000000000.0; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: a Decimal field with this InitValue is the declaration under test
table 68453 "DEC InitRange Below Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Decimal) { InitValue = -1000000000000000.0; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: a Decimal field with this InitValue is the declaration under test
table 68454 "DEC InitRange AboveCent Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Decimal) { InitValue = 999999999999999.995; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: a Decimal field with this InitValue is the declaration under test
table 68455 "DEC InitRange BelowCent Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Decimal) { InitValue = -999999999999999.995; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: fields with MaxValue and MinValue are the declarations under test
table 68456 "DEC InitRange Bound Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Max100; Decimal) { MaxValue = 100; }
        field(3; MinM100; Decimal) { MinValue = -100; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 68457 "DEC InitRange Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Limit: Record "DEC InitRange Limit Row";
    begin
        Limit.DeleteAll();
    end;

    [Test]
    procedure DecimalField_Init_InitValueAtUpperLimit_KeepsValue()
    // CLAIM: Init gives a Decimal field an InitValue of 999999999999999.99, and Insert stores it.
    var
        Row: Record "DEC InitRange Limit Row";
        Stored: Record "DEC InitRange Limit Row";
    begin
        Initialize();
        Row.Init();
        Assert.AreEqual(999999999999999.99, Row.AtMax, 'after Init');
        Row.Id := 1;
        Row.Insert();
        Stored.Get(1);
        Assert.AreEqual(999999999999999.99, Stored.AtMax, 'after Insert and Get');
    end;

    [Test]
    procedure DecimalField_Init_InitValueAtLowerLimit_KeepsValue()
    // CLAIM: Init gives a Decimal field an InitValue of -999999999999999.99, and Insert stores it.
    var
        Row: Record "DEC InitRange Limit Row";
        Stored: Record "DEC InitRange Limit Row";
    begin
        Initialize();
        Row.Init();
        Assert.AreEqual(-999999999999999.99, Row.AtMin, 'after Init');
        Row.Id := 1;
        Row.Insert();
        Stored.Get(1);
        Assert.AreEqual(-999999999999999.99, Stored.AtMin, 'after Insert and Get');
    end;

    [Test]
    procedure DecimalField_Init_InitValueWholeNextToLimit_KeepsValue()
    // CLAIM: Init gives a Decimal field an InitValue of 999999999999999.0.
    var
        Row: Record "DEC InitRange Limit Row";
        Stored: Record "DEC InitRange Limit Row";
    begin
        Initialize();
        Row.Init();
        Assert.AreEqual(999999999999999.0, Row.Whole, 'after Init');
        Row.Id := 1;
        Row.Insert();
        Stored.Get(1);
        Assert.AreEqual(999999999999999.0, Stored.Whole, 'after Insert and Get');
    end;

    [Test]
    procedure DecimalField_Init_InitValueAtLimitZeroDecimalPlaces_KeepsDecimals()
    // CLAIM: DecimalPlaces = 0 : 0 does not round an InitValue of 999999999999999.99.
    var
        Row: Record "DEC InitRange Limit Row";
        Stored: Record "DEC InitRange Limit Row";
    begin
        Initialize();
        Row.Init();
        Assert.AreEqual(999999999999999.99, Row.NoPlaces, 'after Init');
        Row.Id := 1;
        Row.Insert();
        Stored.Get(1);
        Assert.AreEqual(999999999999999.99, Stored.NoPlaces, 'after Insert and Get');
    end;

    [Test]
    procedure DecimalField_Validate_InitValueAtUpperLimit_Succeeds()
    // CLAIM: Validate accepts the InitValue at the upper limit that Init put into the field.
    var
        Row: Record "DEC InitRange Limit Row";
    begin
        Initialize();
        Row.Init();
        Row.Validate(AtMax, Row.AtMax);
        Assert.AreEqual(999999999999999.99, Row.AtMax, 'after Validate');
    end;

    [Test]
    procedure DecimalField_Read_InitValueAboveRange_RaisesEvaluate()
    // CLAIM: Init succeeds with an InitValue of 1000000000000000.0, and reading the field raises Evaluate.
    var
        Row: Record "DEC InitRange Above Row";
        Copied: Decimal;
    begin
        Initialize();
        Row.Init();
        asserterror Copied := Row.Value;
        Assert.ExpectedErrorCode('Evaluate');
        Assert.ExpectedError('1000000000000000.0');
    end;

    [Test]
    procedure DecimalField_Read_InitValueBelowRange_RaisesEvaluate()
    // CLAIM: Init succeeds with an InitValue of -1000000000000000.0, and reading the field raises Evaluate.
    var
        Row: Record "DEC InitRange Below Row";
        Copied: Decimal;
    begin
        Initialize();
        Row.Init();
        asserterror Copied := Row.Value;
        Assert.ExpectedErrorCode('Evaluate');
        Assert.ExpectedError('-1000000000000000.0');
    end;

    [Test]
    procedure DecimalField_Read_InitValueHalfCentAboveRange_RaisesEvaluate()
    // CLAIM: An InitValue of 999999999999999.995 is not rounded to the limit: reading the field raises Evaluate.
    var
        Row: Record "DEC InitRange AboveCent Row";
        Copied: Decimal;
    begin
        Initialize();
        Row.Init();
        asserterror Copied := Row.Value;
        Assert.ExpectedErrorCode('Evaluate');
        Assert.ExpectedError('999999999999999.995');
    end;

    [Test]
    procedure DecimalField_Read_InitValueHalfCentBelowRange_RaisesEvaluate()
    // CLAIM: An InitValue of -999999999999999.995 is not rounded to the limit: reading the field raises Evaluate.
    var
        Row: Record "DEC InitRange BelowCent Row";
        Copied: Decimal;
    begin
        Initialize();
        Row.Init();
        asserterror Copied := Row.Value;
        Assert.ExpectedErrorCode('Evaluate');
        Assert.ExpectedError('-999999999999999.995');
    end;

    [Test]
    procedure DecimalField_Read_FreshRecordInitValueAboveRange_RaisesEvaluate()
    // CLAIM: reading such a field of a record variable on which Init was never called raises Evaluate.
    var
        Row: Record "DEC InitRange Above Row";
        Copied: Decimal;
    begin
        Initialize();
        asserterror Copied := Row.Value;
        Assert.ExpectedErrorCode('Evaluate');
        Assert.ExpectedError('1000000000000000.0');
    end;

    [Test]
    procedure DecimalField_Assign_BeforeFirstRead_ReplacesInitValueAboveRange()
    // CLAIM: a value assigned after Init and before the first read replaces the InitValue past the range without an error.
    var
        Row: Record "DEC InitRange Above Row";
    begin
        Initialize();
        Row.Init();
        Row.Value := 5;
        Assert.AreEqual(5.0, Row.Value, 'assigned value');
    end;

    [Test]
    procedure Record_Insert_InitValueAboveRange_RaisesEvaluate()
    // CLAIM: Insert of a record whose field still holds an InitValue past the range raises Evaluate.
    var
        Row: Record "DEC InitRange Above Row";
    begin
        Initialize();
        Row.Init();
        Row.Id := 1;
        asserterror Row.Insert();
        Assert.ExpectedErrorCode('Evaluate');
        Assert.ExpectedError('1000000000000000.0');
    end;

    [Test]
    procedure FieldRef_Value_InitValueAboveRange_RaisesEvaluate()
    // CLAIM: RecordRef.Init succeeds with an InitValue past the range, and reading FieldRef.Value raises Evaluate.
    var
        Ref: RecordRef;
        Copied: Decimal;
    begin
        Initialize();
        Ref.Open(Database::"DEC InitRange Above Row");
        Ref.Init();
        asserterror Copied := Ref.Field(2).Value;
        Assert.ExpectedErrorCode('Evaluate');
        Assert.ExpectedError('1000000000000000.0');
    end;

    [Test]
    procedure DecimalField_Validate_BelowRangeOnMaxValueField_RaisesRangeError()
    // CLAIM: Validate of -1000000000000000.0 into a field with MaxValue = 100 raises OutsidePermittedRange and keeps the value, while 101 is accepted.
    var
        Row: Record "DEC InitRange Bound Row";
    begin
        Initialize();
        Row.Validate(Max100, 101);
        Assert.AreEqual(101, Row.Max100, 'Validate past the property bound');
        asserterror Row.Validate(Max100, -1000000000000000.0);
        Assert.ExpectedErrorCode('OutsidePermittedRange');
        Assert.AreEqual(101, Row.Max100, 'value after the range error');
    end;

    [Test]
    procedure DecimalField_Validate_AboveRangeOnMinValueField_RaisesRangeError()
    // CLAIM: Validate of 1000000000000000.0 into a field with MinValue = -100 raises OutsidePermittedRange and keeps the value, while -101 is accepted.
    var
        Row: Record "DEC InitRange Bound Row";
    begin
        Initialize();
        Row.Validate(MinM100, -101);
        Assert.AreEqual(-101, Row.MinM100, 'Validate past the property bound');
        asserterror Row.Validate(MinM100, 1000000000000000.0);
        Assert.ExpectedErrorCode('OutsidePermittedRange');
        Assert.AreEqual(-101, Row.MinM100, 'value after the range error');
    end;
}
