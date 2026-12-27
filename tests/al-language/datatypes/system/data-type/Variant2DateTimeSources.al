// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-variant2date-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: Variant2Date takes a Date or DateTime variant, Variant2Time a Time or DateTime variant; a DateTime gives its date or time part,
// an undefined DateTime gives 0D or 0T without an error. Every other content raises InvalidType.
// BC versions: 27, 28, 29

table 96416 "PKV Row"
{
    fields
    {
        field(1; "No."; Integer) { }
    }
}

codeunit 96491 "PKF Variant2Date DateTime"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Variant2DateTime_Date_Returns()
    var
        V: Variant;
    begin
        V := 20250615D;
        Assert.AreEqual('2025-06-15', Format(Variant2Date(V), 0, 9), 'Variant2Date');
    end;

    [Test]
    procedure Variant2DateTime_Date0_Returns()
    var
        V: Variant;
        D0: Date;
    begin
        V := D0;
        Assert.AreEqual('', Format(Variant2Date(V), 0, 9), 'Variant2Date');
    end;

    [Test]
    procedure Variant2DateTime_Closing_Returns()
    var
        V: Variant;
    begin
        V := ClosingDate(20251231D);
        Assert.AreEqual('2025-12-31', Format(Variant2Date(V), 0, 9), 'Variant2Date');
    end;

    [Test]
    procedure Variant2DateTime_Time_Returns()
    var
        V: Variant;
    begin
        V := 143059.123T;
        Assert.AreEqual('14:30:59.123', Format(Variant2Time(V), 0, 9), 'Variant2Time');
    end;

    [Test]
    procedure Variant2DateTime_Time0_Returns()
    var
        V: Variant;
        T0: Time;
    begin
        V := T0;
        Assert.AreEqual('', Format(Variant2Time(V), 0, 9), 'Variant2Time');
    end;

    [Test]
    procedure Variant2DateTime_DtUndef_Returns()
    var
        V: Variant;
        DT: DateTime;
    begin
        V := DT;
        Assert.AreEqual('', Format(Variant2Date(V), 0, 9), 'Variant2Date');
        Assert.AreEqual('', Format(Variant2Time(V), 0, 9), 'Variant2Time');
    end;

    [Test]
    procedure Variant2DateTime_Dt000000_Returns()
    var
        V: Variant;
    begin
        V := CreateDateTime(20250615D, 000000T);
        Assert.AreEqual('2025-06-15', Format(Variant2Date(V), 0, 9), 'Variant2Date');
        Assert.AreEqual('00:00:00', Format(Variant2Time(V), 0, 9), 'Variant2Time');
    end;

    [Test]
    procedure Variant2DateTime_Dt120000_Returns()
    var
        V: Variant;
    begin
        V := CreateDateTime(20250615D, 120000T);
        Assert.AreEqual('2025-06-15', Format(Variant2Date(V), 0, 9), 'Variant2Date');
        Assert.AreEqual('12:00:00', Format(Variant2Time(V), 0, 9), 'Variant2Time');
    end;

    [Test]
    procedure Variant2DateTime_Dt235959_Returns()
    var
        V: Variant;
    begin
        V := CreateDateTime(20250615D, 235959T);
        Assert.AreEqual('2025-06-15', Format(Variant2Date(V), 0, 9), 'Variant2Date');
        Assert.AreEqual('23:59:59', Format(Variant2Time(V), 0, 9), 'Variant2Time');
    end;

    [Test]
    procedure Variant2DateTime_Dt235959999_Returns()
    var
        V: Variant;
    begin
        V := CreateDateTime(20250615D, 235959.999T);
        Assert.AreEqual('2025-06-15', Format(Variant2Date(V), 0, 9), 'Variant2Date');
        Assert.AreEqual('23:59:59.999', Format(Variant2Time(V), 0, 9), 'Variant2Time');
    end;

    [Test]
    procedure Variant2DateTime_DtZbefore_SameAsDT2DateAndDT2Time()
    var
        V: Variant;
        DT: DateTime;
    begin
        Evaluate(DT, '2025-06-15T23:30:00Z', 9);
        V := DT;
        Assert.AreEqual(DT2Date(DT), Variant2Date(V), 'DT2Date of the same value');
        Assert.AreEqual(DT2Time(DT), Variant2Time(V), 'DT2Time of the same value');
    end;

    [Test]
    procedure Variant2DateTime_DtZafter_SameAsDT2DateAndDT2Time()
    var
        V: Variant;
        DT: DateTime;
    begin
        Evaluate(DT, '2025-06-16T00:30:00Z', 9);
        V := DT;
        Assert.AreEqual(DT2Date(DT), Variant2Date(V), 'DT2Date of the same value');
        Assert.AreEqual(DT2Time(DT), Variant2Time(V), 'DT2Time of the same value');
    end;

    [Test]
    procedure Variant2DateTime_DtOffsetPlus_SameAsDT2DateAndDT2Time()
    var
        V: Variant;
        DT: DateTime;
    begin
        Evaluate(DT, '2025-06-16T01:00:00+02:00', 9);
        V := DT;
        Assert.AreEqual(DT2Date(DT), Variant2Date(V), 'DT2Date of the same value');
        Assert.AreEqual(DT2Time(DT), Variant2Time(V), 'DT2Time of the same value');
    end;

    [Test]
    procedure Variant2DateTime_DtOffsetMinus_SameAsDT2DateAndDT2Time()
    var
        V: Variant;
        DT: DateTime;
    begin
        Evaluate(DT, '2025-06-15T23:00:00-02:00', 9);
        V := DT;
        Assert.AreEqual(DT2Date(DT), Variant2Date(V), 'DT2Date of the same value');
        Assert.AreEqual(DT2Time(DT), Variant2Time(V), 'DT2Time of the same value');
    end;

    [Test]
    procedure Variant2DateTime_DtNoTime_Returns()
    var
        V: Variant;
    begin
        V := CreateDateTime(20250615D, 0T);
        Assert.AreEqual('2025-06-15', Format(Variant2Date(V), 0, 9), 'Variant2Date');
        Assert.AreEqual('00:00:00', Format(Variant2Time(V), 0, 9), 'Variant2Time');
    end;

    [Test]
    procedure Variant2DateTime_Variantofvariant_Returns()
    var
        V: Variant;
        W: Variant;
    begin
        W := 20250615D;
        V := W;
        Assert.AreEqual('2025-06-15', Format(Variant2Date(V), 0, 9), 'Variant2Date');
    end;


}

codeunit 96504 "PKF Variant2Date Refused"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Variant2DateTime_Date_Refused()
    var
        V: Variant;
        TimeResult: Time;
    begin
        V := 20250615D;
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Date0_Refused()
    var
        V: Variant;
        TimeResult: Time;
        D0: Date;
    begin
        V := D0;
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Closing_Refused()
    var
        V: Variant;
        TimeResult: Time;
    begin
        V := ClosingDate(20251231D);
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Time_Refused()
    var
        V: Variant;
        DateResult: Date;
    begin
        V := 143059.123T;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Time0_Refused()
    var
        V: Variant;
        DateResult: Date;
        T0: Time;
    begin
        V := T0;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Int_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        V := 5;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Int0_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        V := 0;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Bigint_Refused()
    var
        V: Variant;
        DateResult: Date;
        B: BigInteger;
        TimeResult: Time;
    begin
        B := 5;
        V := B;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Decimal_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        V := 5.5;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Duration_Refused()
    var
        V: Variant;
        DateResult: Date;
        U: Duration;
        TimeResult: Time;
    begin
        U := 5000;
        V := U;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Textdate_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        V := '2025-06-15';
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Texttime_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        V := '12:00:00';
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Textplain_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        V := 'abc';
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Textempty_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        V := '';
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Code_Refused()
    var
        V: Variant;
        DateResult: Date;
        K: Code[20];
        TimeResult: Time;
    begin
        K := '2025-06-15';
        V := K;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Boolean_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        V := true;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Guid_Refused()
    var
        V: Variant;
        DateResult: Date;
        G: Guid;
        TimeResult: Time;
    begin
        V := G;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Record_Refused()
    var
        V: Variant;
        DateResult: Date;
        Rec: Record "PKV Row";
        TimeResult: Time;
    begin
        V := Rec;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Recordid_Refused()
    var
        V: Variant;
        DateResult: Date;
        Rid: RecordId;
        TimeResult: Time;
    begin
        V := Rid;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Dateformula_Refused()
    var
        V: Variant;
        DateResult: Date;
        Df: DateFormula;
        TimeResult: Time;
    begin
        V := Df;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Emptyvariant_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Cleared_Refused()
    var
        V: Variant;
        DateResult: Date;
        TimeResult: Time;
    begin
        V := 20250615D;
        Clear(V);
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure Variant2DateTime_Variantofvariant_Refused()
    var
        V: Variant;
        TimeResult: Time;
        W: Variant;
    begin
        W := 20250615D;
        V := W;
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'error code');
    end;


}
