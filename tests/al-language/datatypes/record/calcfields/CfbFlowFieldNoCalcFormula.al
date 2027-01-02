// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-fieldclass-property
// Scope: in-scope
// Facts (al-runner 12549): a field with FieldClass = FlowField and no CalcFormula, and a filter on it. Finding rows then raises
//   AL:MetadataNotFound (invoke of the Table object with the ID 0), also on an empty table; Find('=') and a filter that excludes every row do not.
//   The error text names the object that made the call (under asserterror in a test that is the test runner) and ends in the emit
//   version of the server, so the assertions leave out both.
// Left out because they raise a platform ArgumentNullException that neither asserterror nor TryFunction catches: Count, IsEmpty and
//   RecordRef.Count with such a filter.
// Not measured: DeleteAll, ModifyAll, a temporary table.

table 88752 "CFB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Amt; Decimal) { }
        field(3; NoCalc; Decimal) { FieldClass = FlowField; }
        field(4; NoCode; Code[10]) { FieldClass = FlowField; }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

codeunit 91331 "CFB NoCalcFormula Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        InvokeTxt: Label 'You tried to invoke the Table object with the ID 0 from the object ', Locked = true;
        NoObjectTxt: Label 'An object with that ID does not exist in the current application compiled with emit version', Locked = true;

    [Test]
    procedure FindFirst_RangeOnNoCalc_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetRange(NoCalc, 5);
        asserterror
            if Row.FindFirst() then;
        ExpectObjectZero();
    end;

    [Test]
    procedure FindLast_RangeOnNoCalc_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetRange(NoCalc, 5);
        asserterror
            if Row.FindLast() then;
        ExpectObjectZero();
    end;

    [Test]
    procedure FindSet_RangeOnNoCalc_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetRange(NoCalc, 5);
        asserterror
            if Row.FindSet() then;
        ExpectObjectZero();
    end;

    [Test]
    procedure FindMinus_RangeOnNoCalc_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetRange(NoCalc, 5);
        asserterror
            if Row.Find('-') then;
        ExpectObjectZero();
    end;

    [Test]
    procedure Next_RangeOnNoCalc_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Assert.IsTrue(Row.FindFirst(), 'unfiltered find');
        Row.SetRange(NoCalc, 5);
        asserterror
            if Row.Next() <> 0 then;
        ExpectObjectZero();
    end;

    [Test]
    procedure CalcSums_RangeOnNoCalc_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetRange(NoCalc, 5);
        asserterror
            Row.CalcSums(Amt);
        ExpectObjectZero();
    end;

    [Test]
    procedure FindEquals_RangeOnNoCalc_IsFalse()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetRange(NoCalc, 5);
        Assert.IsFalse(Row.Find('='), 'Find(=)');
    end;

    [Test]
    procedure FindFirst_NoRowPassesTheOtherFilter_IsFalse()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetRange(NoCalc, 5);
        Row.SetRange(PK, 'ZZZ');
        Assert.IsFalse(Row.FindFirst(), 'FindFirst');
    end;

    [Test]
    procedure FindFirst_EmptyTable_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(false);
        Row.SetRange(NoCalc, 5);
        asserterror
            if Row.FindFirst() then;
        ExpectObjectZero();
    end;

    [Test]
    procedure FindSet_EmptyTable_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(false);
        Row.SetRange(NoCalc, 5);
        asserterror
            if Row.FindSet() then;
        ExpectObjectZero();
    end;

    [Test]
    procedure FindFirst_RangeZero_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetRange(NoCalc, 0);
        asserterror
            if Row.FindFirst() then;
        ExpectObjectZero();
    end;

    [Test]
    procedure FindFirst_FilterNotZero_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetFilter(NoCalc, '<>0');
        asserterror
            if Row.FindFirst() then;
        ExpectObjectZero();
    end;

    [Test]
    procedure FindFirst_BlankCodeFilter_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetFilter(NoCode, '%1', '');
        asserterror
            if Row.FindFirst() then;
        ExpectObjectZero();
    end;

    [Test]
    procedure FindFirst_FilterInGroup2_RaisesObjectZero()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.FilterGroup(2);
        Row.SetRange(NoCalc, 5);
        Row.FilterGroup(0);
        asserterror
            if Row.FindFirst() then;
        ExpectObjectZero();
    end;

    [Test]
    procedure Get_IgnoresTheFilter_CalcFieldsRaises()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        Row.SetRange(NoCalc, 5);
        Assert.IsTrue(Row.Get('A'), 'Get');
        asserterror
            Row.CalcFields(NoCalc);
        Assert.AreEqual('DB:FieldIsNotCFormula', GetLastErrorCode(), 'code');
        Assert.ExpectedError('You must define a CalcFormula for the NoCalc FlowField in the CFB Row table.');
    end;

    [Test]
    procedure SetAutoCalcFields_NoCalcFormula_Raises()
    var
        Row: Record "CFB Row";
    begin
        Seed(true);
        asserterror
            Row.SetAutoCalcFields(NoCalc);
        Assert.AreEqual('DB:FieldIsNotCFormula', GetLastErrorCode(), 'code');
    end;

    local procedure ExpectObjectZero()
    begin
        Assert.AreEqual('AL:MetadataNotFound', GetLastErrorCode(), 'code');
        Assert.ExpectedError(InvokeTxt);
        Assert.ExpectedError(NoObjectTxt);
    end;

    local procedure Seed(Rows: Boolean)
    var
        Row: Record "CFB Row";
    begin
        Row.DeleteAll();
        if Rows then begin
            Row.PK := 'A';
            Row.Amt := 1;
            Row.Insert();
            Row.PK := 'B';
            Row.Amt := 2;
            Row.Insert();
        end;
        Commit();
    end;
}
