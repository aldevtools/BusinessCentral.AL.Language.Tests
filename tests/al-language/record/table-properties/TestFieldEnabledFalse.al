// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Assert (60021), enum ALT Color (60010)
// BC versions: 27.5+
// What record code reads and filters on a table field declared Enabled = false (al-runner aldevtools/BusinessCentral.AL.Runner#12330):
//   - After assignment, record assignment, Copy, TransferFields, Validate (the OnValidate trigger runs and reads the default),
//     FieldRef.Value, FieldRef.Validate, temporary and database Insert / Modify / Get the field reads its default value.
//   - Init does not apply the InitValue of a disabled Integer field.
//   - A Boolean field added by a table extension behaves the same under assignment, copies, TransferFields and Insert / Modify / Get.
//   - TransferFields FROM the field into an enabled field of the same number leaves the target's value as it was.
//   - TestField on it raises after an assignment; CalcSums on a disabled Decimal field raises nothing.
//   - SetRange, SetFilter and FieldRef.SetRange with a value on it are an error. BC 28.5 and 29 raise in that statement;
//     BC 27.5 accepts it, sets the filter, and Count() raises an SQL error. SetRange without a value raises nothing.
// FieldActive, FieldExist and FieldCount of a disabled field: datatypes/record/fieldactive/TestRowVersionFieldNumberFieldActiveContracts.al.

// local object: the field property Enabled = false is what is measured; no shared fixture declares it on these types.
table 69480 "REC Disabled Field Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Flag On"; Boolean) { }
        field(3; "Flag Off"; Boolean) { Enabled = false; }
        field(4; "Int Off"; Integer)
        {
            Enabled = false;

            trigger OnValidate()
            begin
                "Trigger Ran" := true;
                "Seen In Trigger" := "Int Off";
            end;
        }
        field(5; "Text Off"; Text[30]) { Enabled = false; }
        field(6; "Trigger Ran"; Boolean) { }
        field(7; "Seen In Trigger"; Integer) { }
        field(9; "Text On"; Text[30]) { }
        field(10; "Int On"; Integer) { }
        field(11; "Code Off"; Code[10]) { Enabled = false; }
        field(12; "Decimal Off"; Decimal) { Enabled = false; }
        field(13; "BigInteger Off"; BigInteger) { Enabled = false; }
        field(14; "Date Off"; Date) { Enabled = false; }
        field(15; "Time Off"; Time) { Enabled = false; }
        field(16; "DateTime Off"; DateTime) { Enabled = false; }
        field(17; "Duration Off"; Duration) { Enabled = false; }
        field(18; "Option Off"; Option) { Enabled = false; OptionMembers = Zero,One,Two; }
        field(19; "Enum Off"; Enum "ALT Color") { Enabled = false; }
        field(20; "Guid Off"; Guid) { Enabled = false; }
        field(21; "DateFormula Off"; DateFormula) { Enabled = false; }
        field(22; "RecordId Off"; RecordId) { Enabled = false; }
        field(23; "Blob Off"; Blob) { Enabled = false; }
        field(24; "Init Off"; Integer) { Enabled = false; InitValue = 7; }
        field(25; "Init On"; Integer) { InitValue = 7; }
        field(26; "Decimal On"; Decimal) { }
        field(27; "Code On"; Code[10]) { }
        field(28; "BigInteger On"; BigInteger) { }
        field(29; "Date On"; Date) { }
        field(30; "Time On"; Time) { }
        field(31; "DateTime On"; DateTime) { }
        field(32; "Duration On"; Duration) { }
        field(33; "Option On"; Option) { OptionMembers = Zero,One,Two; }
        field(34; "Enum On"; Enum "ALT Color") { }
        field(35; "Guid On"; Guid) { }
        field(36; "DateFormula On"; DateFormula) { }
        field(37; "RecordId On"; RecordId) { }
        field(38; "Blob On"; Blob) { }
        field(39; "Int Trg On"; Integer)
        {
            trigger OnValidate()
            begin
                "Seen In Trigger" := "Int Trg On";
            end;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: the same field numbers as REC Disabled Field Row with every field enabled, the other side of TransferFields.
table 69481 "REC Disabled Field Plain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Flag On"; Boolean) { }
        field(3; "Flag Off"; Boolean) { }
        field(9; "Text On"; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: a disabled field that a table extension adds.
tableextension 69482 "REC Disabled Field Ext" extends "REC Disabled Field Row"
{
    fields
    {
        field(69482; "Ext Off"; Boolean) { Enabled = false; }
        field(69483; "Ext On"; Boolean) { }
    }
}

codeunit 69483 "REC Disabled Field Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "REC Disabled Field Row";
        Plain: Record "REC Disabled Field Plain";
    begin
        Row.DeleteAll();
        Plain.DeleteAll();
        ClearLastError();
    end;

    local procedure SetAll(var Row: Record "REC Disabled Field Row")
    begin
        Row."Flag Off" := true;
        Row."Ext Off" := true;
        Row."Text Off" := 'x';
        Row."Int Off" := 5;
        Row."Decimal Off" := 1.5;
        Row."Flag On" := true;
        Row."Ext On" := true;
        Row."Text On" := 'x';
        Row."Int On" := 5;
        Row."Decimal On" := 1.5;
    end;

    local procedure AssertOffDefaultOnKept(Row: Record "REC Disabled Field Row")
    begin
        Assert.IsFalse(Row."Flag Off", 'disabled Boolean');
        Assert.IsFalse(Row."Ext Off", 'disabled Boolean of the table extension');
        Assert.AreEqual('', Row."Text Off", 'disabled Text');
        Assert.AreEqual(0, Row."Int Off", 'disabled Integer');
        Assert.AreEqual(0, Row."Decimal Off", 'disabled Decimal');
        Assert.IsTrue(Row."Flag On", 'control: enabled Boolean');
        Assert.IsTrue(Row."Ext On", 'control: enabled Boolean of the table extension');
        Assert.AreEqual('x', Row."Text On", 'control: enabled Text');
        Assert.AreEqual(5, Row."Int On", 'control: enabled Integer');
        Assert.AreEqual(1.5, Row."Decimal On", 'control: enabled Decimal');
    end;

    [Test]
    procedure Record_Assign_DisabledField_ReadsDefaultValue()
    // CLAIM: a value assigned to a disabled Boolean, Text, Integer or Decimal field, also of a table extension, is not kept.
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();

        SetAll(Row);

        AssertOffDefaultOnKept(Row);
    end;

    [Test]
    procedure Record_Assign_DisabledFieldOfOtherTypes_ReadsDefaultValue()
    // CLAIM: the same for Code, BigInteger, Date, Time, DateTime, Duration, Option, Enum, Guid, DateFormula, RecordId and Blob fields.
    var
        Row: Record "REC Disabled Field Row";
        Plain: Record "REC Disabled Field Plain";
        OutStr: OutStream;
        NoDate: Date;
        NoTime: Time;
        NoDateTime: DateTime;
        NoDuration: Duration;
        NoGuid: Guid;
        NoRecordId: RecordId;
        SomeGuid: Guid;
        SomeDate: Date;
        NoBig: BigInteger;
        SomeBig: BigInteger;
        SomeDuration: Duration;
    begin
        Initialize();
        Evaluate(SomeGuid, '{11111111-2222-3333-4444-555555555555}');
        SomeDate := DMY2Date(2, 3, 2026);
        SomeBig := 6;
        SomeDuration := 1000;
        Plain."No." := 'RID';

        Row."Code Off" := 'C';
        Row."BigInteger Off" := SomeBig;
        Row."Date Off" := SomeDate;
        Row."Time Off" := 120000T;
        Row."DateTime Off" := CreateDateTime(SomeDate, 120000T);
        Row."Duration Off" := SomeDuration;
        Row."Option Off" := Row."Option Off"::Two;
        Row."Enum Off" := Row."Enum Off"::Red;
        Row."Guid Off" := SomeGuid;
        Evaluate(Row."DateFormula Off", '<1D>');
        Row."RecordId Off" := Plain.RecordId();
        Row."Blob Off".CreateOutStream(OutStr);
        OutStr.WriteText('abc');

        Row."Code On" := 'C';
        Row."BigInteger On" := SomeBig;
        Row."Date On" := SomeDate;
        Row."Time On" := 120000T;
        Row."DateTime On" := CreateDateTime(SomeDate, 120000T);
        Row."Duration On" := SomeDuration;
        Row."Option On" := Row."Option On"::Two;
        Row."Enum On" := Row."Enum On"::Red;
        Row."Guid On" := SomeGuid;
        Evaluate(Row."DateFormula On", '<1D>');
        Row."RecordId On" := Plain.RecordId();
        Row."Blob On".CreateOutStream(OutStr);
        OutStr.WriteText('abc');

        Assert.AreEqual('', Row."Code Off", 'disabled Code');
        Assert.AreEqual(NoBig, Row."BigInteger Off", 'disabled BigInteger');
        Assert.AreEqual(NoDate, Row."Date Off", 'disabled Date');
        Assert.AreEqual(NoTime, Row."Time Off", 'disabled Time');
        Assert.AreEqual(NoDateTime, Row."DateTime Off", 'disabled DateTime');
        Assert.AreEqual(NoDuration, Row."Duration Off", 'disabled Duration');
        Assert.IsTrue(Row."Option Off" = Row."Option Off"::Zero, 'disabled Option');
        Assert.AreEqual(0, Row."Enum Off".AsInteger(), 'disabled Enum');
        Assert.AreEqual(NoGuid, Row."Guid Off", 'disabled Guid');
        Assert.AreEqual('', Format(Row."DateFormula Off"), 'disabled DateFormula');
        Assert.AreEqual(NoRecordId, Row."RecordId Off", 'disabled RecordId');
        Assert.AreEqual(0, Row."Blob Off".Length(), 'disabled Blob');

        Assert.AreEqual('C', Row."Code On", 'control: Code');
        Assert.AreEqual(SomeBig, Row."BigInteger On", 'control: BigInteger');
        Assert.AreEqual(SomeDate, Row."Date On", 'control: Date');
        Assert.AreEqual(120000T, Row."Time On", 'control: Time');
        Assert.AreEqual(CreateDateTime(SomeDate, 120000T), Row."DateTime On", 'control: DateTime');
        Assert.AreEqual(SomeDuration, Row."Duration On", 'control: Duration');
        Assert.IsTrue(Row."Option On" = Row."Option On"::Two, 'control: Option');
        Assert.AreEqual(1, Row."Enum On".AsInteger(), 'control: Enum');
        Assert.AreEqual(SomeGuid, Row."Guid On", 'control: Guid');
        Assert.AreNotEqual('', Format(Row."DateFormula On"), 'control: DateFormula');
        Assert.AreEqual(Plain.RecordId(), Row."RecordId On", 'control: RecordId');
        Assert.AreNotEqual(0, Row."Blob On".Length(), 'control: Blob');
    end;

    [Test]
    procedure Record_Init_DisabledFieldWithInitValue_ReadsDefaultValue()
    // CLAIM: Init does not apply the InitValue of a disabled field.
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();

        Row.Init();

        Assert.AreEqual(0, Row."Init Off", 'disabled field with InitValue = 7');
        Assert.AreEqual(7, Row."Init On", 'control: enabled field with InitValue = 7');
    end;

    [Test]
    procedure Record_AssignAndCopy_DisabledField_ReadsDefaultValue()
    // CLAIM: record assignment and Copy carry no value in a disabled field.
    var
        Row: Record "REC Disabled Field Row";
        Assigned: Record "REC Disabled Field Row";
        Copied: Record "REC Disabled Field Row";
    begin
        Initialize();
        SetAll(Row);

        Assigned := Row;
        Copied.Copy(Row);

        AssertOffDefaultOnKept(Assigned);
        AssertOffDefaultOnKept(Copied);
    end;

    [Test]
    procedure Record_InsertModifyGet_TemporaryDisabledFieldAfterAssignment_ReadsDefaultValue()
    // CLAIM: after assignment and Insert or Modify, Get on a temporary record reads the default of a disabled field.
    var
        Row: Record "REC Disabled Field Row" temporary;
    begin
        Initialize();
        Row."No." := 'A';
        SetAll(Row);
        Row.Insert();
        Clear(Row);
        Row.Get('A');
        AssertOffDefaultOnKept(Row);

        SetAll(Row);
        Row.Modify();
        Clear(Row);
        Row.Get('A');
        AssertOffDefaultOnKept(Row);
    end;

    [Test]
    procedure Record_InsertModifyGet_DisabledFieldAfterAssignment_ReadsDefaultValue()
    // CLAIM: after assignment and Insert or Modify, Get from the database reads the default of a disabled field.
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();
        Row."No." := 'A';
        SetAll(Row);
        Row.Insert();
        SelectLatestVersion();
        Clear(Row);
        Row.Get('A');
        AssertOffDefaultOnKept(Row);

        SetAll(Row);
        Row.Modify();
        AssertOffDefaultOnKept(Row);
        Commit();
        SelectLatestVersion();
        Clear(Row);
        Row.Get('A');
        AssertOffDefaultOnKept(Row);
    end;

    [Test]
    procedure Record_TransferFields_IntoDisabledField_ReadsDefaultValue()
    // CLAIM: after TransferFields a disabled target field reads its default, also when the source is an enabled field of another table.
    var
        Row: Record "REC Disabled Field Row";
        Target: Record "REC Disabled Field Row";
        Plain: Record "REC Disabled Field Plain";
    begin
        Initialize();
        SetAll(Row);
        Target.TransferFields(Row);
        AssertOffDefaultOnKept(Target);

        Plain."Flag Off" := true;
        Plain."Flag On" := true;
        Clear(Target);
        Target.TransferFields(Plain);
        Assert.IsFalse(Target."Flag Off", 'disabled target of an enabled source');
        Assert.IsTrue(Target."Flag On", 'control: enabled field');
    end;

    [Test]
    procedure Record_TransferFields_FromDisabledField_LeavesTheTargetValue()
    // CLAIM: a disabled source field is not transferred: the enabled target field of the same number keeps its value.
    var
        Row: Record "REC Disabled Field Row";
        Plain: Record "REC Disabled Field Plain";
    begin
        Initialize();
        Row."Flag On" := true;
        Plain."Flag Off" := true;
        Plain."Text On" := 'y';

        Plain.TransferFields(Row);

        Assert.IsTrue(Plain."Flag Off", 'enabled target of the disabled source keeps its value');
        Assert.IsTrue(Plain."Flag On", 'control: field 2 was transferred');
        Assert.AreEqual('', Plain."Text On", 'control: a blank enabled source field does overwrite the target');
    end;

    [Test]
    procedure Record_Validate_DisabledField_RunsTriggerThatReadsDefaultValue()
    // CLAIM: Validate on a disabled Integer field runs OnValidate; Rec reads 0 inside it and the field reads 0 afterwards.
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();
        Row."Seen In Trigger" := -1;

        Row.Validate("Int Off", 5);

        Assert.IsTrue(Row."Trigger Ran", 'OnValidate ran');
        Assert.AreEqual(0, Row."Seen In Trigger", 'Rec inside OnValidate');
        Assert.AreEqual(0, Row."Int Off", 'after Validate');

        Row."Seen In Trigger" := -1;
        Row.Validate("Int Trg On", 5);
        Assert.AreEqual(5, Row."Seen In Trigger", 'control: enabled field inside OnValidate');
    end;

    [Test]
    procedure Record_TestField_DisabledFieldAfterAssignment_Raises()
    // CLAIM: TestField on a disabled field raises after the field was assigned; on the enabled field it passes.
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();
        Row."Flag Off" := true;
        Row."Flag On" := true;

        Row.TestField("Flag On");
        asserterror Row.TestField("Flag Off");

        Assert.ExpectedErrorCode('TestField');
        Assert.ExpectedError('Flag Off');
    end;

    [Test]
    procedure Record_CalcSums_DisabledDecimalField_ReturnsZero()
    // CLAIM: CalcSums on a disabled Decimal field raises nothing and the field reads 0; on an enabled field it gives the total of the rows.
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();
        Row."No." := 'A';
        Row."Decimal On" := 2.5;
        Row."Decimal Off" := 2.5;
        Row.Insert();
        Clear(Row);
        Row."No." := 'B';
        Row."Decimal On" := 4;
        Row."Decimal Off" := 4;
        Row.Insert();
        Clear(Row);

        Row.CalcSums("Decimal Off");
        Row.CalcSums("Decimal On");

        Assert.AreEqual(0, Row."Decimal Off", 'disabled field');
        Assert.AreEqual(6.5, Row."Decimal On", 'control: total of the enabled field');
    end;

    local procedure InsertTwoRows()
    var
        Row: Record "REC Disabled Field Row";
    begin
        Row."No." := 'A';
        Row."Flag On" := true;
        Row.Insert();
        Clear(Row);
        Row."No." := 'B';
        Row.Insert();
    end;

    [Test]
    procedure Record_SetRange_DisabledField_RaisesNoLaterThanCount()
    // CLAIM: SetRange with a value on a disabled field is an error: on BC 28.5 and 29 SetRange raises and sets no filter; BC 27.5 sets the filter and Count raises an SQL error.
    var
        Row: Record "REC Disabled Field Row";
#if not BC28PLUS
        Found: Integer;
#endif
    begin
        Initialize();
        InsertTwoRows();
        Row.SetRange("Flag On", true);
        Assert.AreEqual(1, Row.Count(), 'control: a filter on an enabled field');
        Row.Reset();

#if BC28PLUS // BC 27.5 sets the filter and raises only at Count()
        asserterror Row.SetRange("Flag Off", true);
        Assert.ExpectedErrorCode('Filter');
        Assert.AreEqual('', Row.GetFilters(), 'no filter was set');
#else
        Row.SetRange("Flag Off", true);
        Assert.AreNotEqual('', Row.GetFilters(), 'BC 27.5 sets the filter');
        asserterror Found := Row.Count();
        Assert.AreEqual('Sql:Sql', GetLastErrorCode(), 'Count raises an SQL error');
#endif
    end;

    [Test]
    procedure Record_SetFilter_DisabledField_RaisesNoLaterThanCount()
    // CLAIM: the same for SetFilter.
    var
        Row: Record "REC Disabled Field Row";
#if not BC28PLUS
        Found: Integer;
#endif
    begin
        Initialize();
        InsertTwoRows();
        Row.SetRange("Flag On", true);
        Assert.AreEqual(1, Row.Count(), 'control: a filter on an enabled field');
        Row.Reset();

#if BC28PLUS // BC 27.5 sets the filter and raises only at Count()
        asserterror Row.SetFilter("Flag Off", '%1', true);
        Assert.ExpectedErrorCode('Filter');
        Assert.AreEqual('', Row.GetFilters(), 'no filter was set');
#else
        Row.SetFilter("Flag Off", '%1', true);
        Assert.AreNotEqual('', Row.GetFilters(), 'BC 27.5 sets the filter');
        asserterror Found := Row.Count();
        Assert.AreEqual('Sql:Sql', GetLastErrorCode(), 'Count raises an SQL error');
#endif
    end;

    [Test]
    procedure FieldRef_SetRange_DisabledField_RaisesNoLaterThanCount()
    // CLAIM: the same for FieldRef.SetRange.
    var
        Row: Record "REC Disabled Field Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
#if not BC28PLUS
        Found: Integer;
#endif
    begin
        Initialize();
        InsertTwoRows();
        RecRef.Open(Database::"REC Disabled Field Row");
        FldRef := RecRef.Field(Row.FieldNo("Flag On"));
        FldRef.SetRange(true);
        Assert.AreEqual(1, RecRef.Count(), 'control: a filter on an enabled field');
        FldRef.SetRange();
        FldRef := RecRef.Field(Row.FieldNo("Flag Off"));

#if BC28PLUS // BC 27.5 sets the filter and raises only at Count()
        asserterror FldRef.SetRange(true);
        Assert.ExpectedErrorCode('Filter');
        Assert.AreEqual('', RecRef.GetFilters(), 'no filter was set');
#else
        FldRef.SetRange(true);
        Assert.AreNotEqual('', RecRef.GetFilters(), 'BC 27.5 sets the filter');
        asserterror Found := RecRef.Count();
        Assert.AreEqual('Sql:Sql', GetLastErrorCode(), 'Count raises an SQL error');
#endif
    end;

    [Test]
    procedure Record_SetRangeWithoutValue_DisabledField_RaisesNothing()
    // CLAIM: SetRange without a value on a disabled field raises nothing and filters nothing; a filter on an enabled field does filter.
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();
        InsertTwoRows();

        Row.SetRange("Flag Off");

        Assert.AreEqual(2, Row.Count(), 'no filter from the disabled field');
        Row.SetRange("Flag On", true);
        Assert.AreEqual(1, Row.Count(), 'control: filter on the enabled field');
    end;

    [Test]
    procedure FieldRef_Active_DisabledField_ReturnsFalse()
    // CLAIM: FieldRef.Active is false for a disabled field.
    var
        Row: Record "REC Disabled Field Row";
        RecRef: RecordRef;
    begin
        Initialize();
        RecRef.Open(Database::"REC Disabled Field Row");

        Assert.IsFalse(RecRef.Field(Row.FieldNo("Flag Off")).Active(), 'disabled field');
        Assert.IsTrue(RecRef.Field(Row.FieldNo("Flag On")).Active(), 'control: enabled field');
    end;

    [Test]
    procedure FieldRef_Value_DisabledField_ReadsDefaultValue()
    // CLAIM: a value assigned through FieldRef.Value to a disabled Boolean field is not kept.
    var
        Row: Record "REC Disabled Field Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Initialize();
        RecRef.GetTable(Row);

        FldRef := RecRef.Field(Row.FieldNo("Flag Off"));
        FldRef.Value := true;
        Assert.AreEqual('false', Format(FldRef.Value(), 0, 9), 'disabled field');

        FldRef := RecRef.Field(Row.FieldNo("Flag On"));
        FldRef.Value := true;
        Assert.AreEqual('true', Format(FldRef.Value(), 0, 9), 'control: enabled field');

        RecRef.SetTable(Row);
        Assert.IsFalse(Row."Flag Off", 'disabled field of the record after SetTable');
        Assert.IsTrue(Row."Flag On", 'control: enabled field of the record after SetTable');
    end;

    [Test]
    procedure FieldRef_Validate_DisabledField_RunsTriggerAndKeepsNothing()
    // CLAIM: FieldRef.Validate on a disabled Integer field runs OnValidate and the value is not kept.
    var
        Row: Record "REC Disabled Field Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Initialize();
        RecRef.GetTable(Row);

        FldRef := RecRef.Field(Row.FieldNo("Int Off"));
        FldRef.Validate(5);
        Assert.AreEqual('0', Format(FldRef.Value(), 0, 9), 'disabled field');
        RecRef.SetTable(Row);
        Assert.IsTrue(Row."Trigger Ran", 'OnValidate ran');
        Assert.AreEqual(0, Row."Int Off", 'disabled field of the record after SetTable');

        FldRef := RecRef.Field(Row.FieldNo("Int Trg On"));
        FldRef.Validate(5);
        Assert.AreEqual('5', Format(FldRef.Value(), 0, 9), 'control: enabled field');
    end;
}
