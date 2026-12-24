// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: the table-field cells, on a stored row.
// Result: asserted; the values of the observe rounds, the same on 27.5, 28.5 and 29.0.
// Not asserted: a conversion that raises an exception no AL code catches (asserterror does not catch it either) ends the
//   test, so no test calls it: AsDateTime() on a value that is no Date, Time or DateTime (also with no row), and
//   AsInteger() and AsDecimal() on a Date, Time or DateTime value.
// Not measured: Char, Byte, RecordId and Media controls; other numbers, texts and locales; a page with triggers beyond
//   OnOpenPage; a table field on a host page; SetValue on a table field; another session language or time zone than the CI
//   containers (en-US, UTC).
// Also pinned, for some cells: testpage/notifications-and-control-values/CaTestPageTests.al (codeunit 84110) and
//   datatypes/testpage/data-type/NewHostNoSourcePartCalls.al.
// RunModal, Trap, and controls with OptionCaption, DecimalPlaces or AutoFormatType are measured in
//   TestPageAsConversionMore.al.
// BC versions: 27-29

codeunit 84390 "LT ASC Field Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        F: TestPage "LT ASC Fields";

    [Test]
    procedure TestField_As_FieldTextEmpty_ResultPerMethod()
    // CLAIM: in the cell Field_TextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextEmpty.Value());
        ReadAsIntegerF('TextEmpty', '');
        ReadAsDecimalF('TextEmpty', '');
        ReadAsBooleanF('TextEmpty', '');
        ReadAsDateF('TextEmpty', '');
        ReadAsTimeF('TextEmpty', '');
        F.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string '''' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string '''' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextBlank_ResultPerMethod()
    // CLAIM: in the cell Field_TextBlank, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextBlank.Value());
        ReadAsIntegerF('TextBlank', '');
        ReadAsDecimalF('TextBlank', '');
        ReadAsBooleanF('TextBlank', '');
        ReadAsDateF('TextBlank', '');
        ReadAsTimeF('TextBlank', '');
        F.Close();
        Observer.Expect('value', ' ');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string '' '' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string '' '' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextWord_ResultPerMethod()
    // CLAIM: in the cell Field_TextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextWord.Value());
        ReadAsIntegerF('TextWord', '');
        ReadAsDecimalF('TextWord', '');
        ReadAsBooleanF('TextWord', '');
        ReadAsDateF('TextWord', '');
        ReadAsTimeF('TextWord', '');
        F.Close();
        Observer.Expect('value', 'abc');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''abc'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''abc'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextNum_ResultPerMethod()
    // CLAIM: in the cell Field_TextNum, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNum.Value());
        ReadAsIntegerF('TextNum', '');
        ReadAsDecimalF('TextNum', '');
        ReadAsBooleanF('TextNum', '');
        ReadAsDateF('TextNum', '');
        ReadAsTimeF('TextNum', '');
        F.Close();
        Observer.Expect('value', '12');
        Observer.Expect('AsInteger', 'ok 12');
        Observer.Expect('AsDecimal', 'ok 12');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:00.011');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextDec_ResultPerMethod()
    // CLAIM: in the cell Field_TextDec, AsDecimal answers; AsInteger, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextDec.Value());
        ReadAsIntegerF('TextDec', '');
        ReadAsDecimalF('TextDec', '');
        ReadAsBooleanF('TextDec', '');
        ReadAsDateF('TextDec', '');
        ReadAsTimeF('TextDec', '');
        F.Close();
        Observer.Expect('value', '12.5');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal', 'ok 12.5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''12.5'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextYes_ResultPerMethod()
    // CLAIM: in the cell Field_TextYes, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextYes.Value());
        ReadAsIntegerF('TextYes', '');
        ReadAsDecimalF('TextYes', '');
        ReadAsBooleanF('TextYes', '');
        ReadAsDateF('TextYes', '');
        ReadAsTimeF('TextYes', '');
        F.Close();
        Observer.Expect('value', 'Yes');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''Yes'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''Yes'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextTrue_ResultPerMethod()
    // CLAIM: in the cell Field_TextTrue, AsBoolean answers; AsInteger, AsDecimal, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTrue.Value());
        ReadAsIntegerF('TextTrue', '');
        ReadAsDecimalF('TextTrue', '');
        ReadAsBooleanF('TextTrue', '');
        ReadAsDateF('TextTrue', '');
        ReadAsTimeF('TextTrue', '');
        F.Close();
        Observer.Expect('value', 'true');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''true'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean', 'ok true');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''true'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextDate_ResultPerMethod()
    // CLAIM: in the cell Field_TextDate, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextDate.Value());
        ReadAsIntegerF('TextDate', '');
        ReadAsDecimalF('TextDate', '');
        ReadAsBooleanF('TextDate', '');
        ReadAsDateF('TextDate', '');
        ReadAsTimeF('TextDate', '');
        F.Close();
        Observer.Expect('value', '2024-02-01');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''2024-02-01'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''2024-02-01'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextTime_ResultPerMethod()
    // CLAIM: in the cell Field_TextTime, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTime.Value());
        ReadAsIntegerF('TextTime', '');
        ReadAsDecimalF('TextTime', '');
        ReadAsBooleanF('TextTime', '');
        ReadAsDateF('TextTime', '');
        ReadAsTimeF('TextTime', '');
        F.Close();
        Observer.Expect('value', '10:20:30');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''10:20:30'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''10:20:30'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextLocalDate_ResultPerMethod()
    // CLAIM: in the cell Field_TextLocalDate, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextLocalDate.Value());
        ReadAsIntegerF('TextLocalDate', '');
        ReadAsDecimalF('TextLocalDate', '');
        ReadAsBooleanF('TextLocalDate', '');
        ReadAsDateF('TextLocalDate', '');
        ReadAsTimeF('TextLocalDate', '');
        F.Close();
        Observer.Expect('value', '02/01/24');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''02/01/24'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''02/01/24'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextThousand_ResultPerMethod()
    // CLAIM: in the cell Field_TextThousand, AsDecimal answers; AsInteger, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextThousand.Value());
        ReadAsIntegerF('TextThousand', '');
        ReadAsDecimalF('TextThousand', '');
        ReadAsBooleanF('TextThousand', '');
        ReadAsDateF('TextThousand', '');
        ReadAsTimeF('TextThousand', '');
        F.Close();
        Observer.Expect('value', '1,000');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal', 'ok 1000');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''1,000'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextNegative_ResultPerMethod()
    // CLAIM: in the cell Field_TextNegative, AsInteger and AsDecimal answer; AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNegative.Value());
        ReadAsIntegerF('TextNegative', '');
        ReadAsDecimalF('TextNegative', '');
        ReadAsBooleanF('TextNegative', '');
        ReadAsDateF('TextNegative', '');
        ReadAsTimeF('TextNegative', '');
        F.Close();
        Observer.Expect('value', '-5');
        Observer.Expect('AsInteger', 'ok -5');
        Observer.Expect('AsDecimal', 'ok -5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The time is not valid.');
        Observer.Expect('AsTime|code', 'InvalidTime');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextNo_ResultPerMethod()
    // CLAIM: in the cell Field_TextNo, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextNo.Value());
        ReadAsIntegerF('TextNo', '');
        ReadAsDecimalF('TextNo', '');
        ReadAsBooleanF('TextNo', '');
        ReadAsDateF('TextNo', '');
        ReadAsTimeF('TextNo', '');
        F.Close();
        Observer.Expect('value', 'No');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''No'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''No'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextZero_ResultPerMethod()
    // CLAIM: in the cell Field_TextZero, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextZero.Value());
        ReadAsIntegerF('TextZero', '');
        ReadAsDecimalF('TextZero', '');
        ReadAsBooleanF('TextZero', '');
        ReadAsDateF('TextZero', '');
        ReadAsTimeF('TextZero', '');
        F.Close();
        Observer.Expect('value', '0');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextFalse_ResultPerMethod()
    // CLAIM: in the cell Field_TextFalse, AsBoolean answers; AsInteger, AsDecimal, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextFalse.Value());
        ReadAsIntegerF('TextFalse', '');
        ReadAsDecimalF('TextFalse', '');
        ReadAsBooleanF('TextFalse', '');
        ReadAsDateF('TextFalse', '');
        ReadAsTimeF('TextFalse', '');
        F.Close();
        Observer.Expect('value', 'false');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''false'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean', 'ok false');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''false'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextTrueSpaced_ResultPerMethod()
    // CLAIM: in the cell Field_TextTrueSpaced, AsBoolean answers; AsInteger, AsDecimal, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextTrueSpaced.Value());
        ReadAsIntegerF('TextTrueSpaced', '');
        ReadAsDecimalF('TextTrueSpaced', '');
        ReadAsBooleanF('TextTrueSpaced', '');
        ReadAsDateF('TextTrueSpaced', '');
        ReadAsTimeF('TextTrueSpaced', '');
        F.Close();
        Observer.Expect('value', ' True ');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string '' True '' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean', 'ok true');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string '' True '' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextIntSpaced_ResultPerMethod()
    // CLAIM: in the cell Field_TextIntSpaced, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextIntSpaced.Value());
        ReadAsIntegerF('TextIntSpaced', '');
        ReadAsDecimalF('TextIntSpaced', '');
        ReadAsBooleanF('TextIntSpaced', '');
        ReadAsDateF('TextIntSpaced', '');
        ReadAsTimeF('TextIntSpaced', '');
        F.Close();
        Observer.Expect('value', ' 12 ');
        Observer.Expect('AsInteger', 'ok 12');
        Observer.Expect('AsDecimal', 'ok 12');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:00.011');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextPlus_ResultPerMethod()
    // CLAIM: in the cell Field_TextPlus, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextPlus.Value());
        ReadAsIntegerF('TextPlus', '');
        ReadAsDecimalF('TextPlus', '');
        ReadAsBooleanF('TextPlus', '');
        ReadAsDateF('TextPlus', '');
        ReadAsTimeF('TextPlus', '');
        F.Close();
        Observer.Expect('value', '+12');
        Observer.Expect('AsInteger', 'ok 12');
        Observer.Expect('AsDecimal', 'ok 12');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:00.011');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextBig_ResultPerMethod()
    // CLAIM: in the cell Field_TextBig, AsDecimal answers; AsInteger, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextBig.Value());
        ReadAsIntegerF('TextBig', '');
        ReadAsDecimalF('TextBig', '');
        ReadAsBooleanF('TextBig', '');
        ReadAsDateF('TextBig', '');
        ReadAsTimeF('TextBig', '');
        F.Close();
        Observer.Expect('value', '2147483648');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal', 'ok 2147483648');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'Value was either too large or too small for an Int32.');
        Observer.Expect('AsTime|code', 'AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTextExp_ResultPerMethod()
    // CLAIM: in the cell Field_TextExp, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TextExp.Value());
        ReadAsIntegerF('TextExp', '');
        ReadAsDecimalF('TextExp', '');
        ReadAsBooleanF('TextExp', '');
        ReadAsDateF('TextExp', '');
        ReadAsTimeF('TextExp', '');
        F.Close();
        Observer.Expect('value', '1e3');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''1e3'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''1e3'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldCodeEmpty_ResultPerMethod()
    // CLAIM: in the cell Field_CodeEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeEmpty.Value());
        ReadAsIntegerF('CodeEmpty', '');
        ReadAsDecimalF('CodeEmpty', '');
        ReadAsBooleanF('CodeEmpty', '');
        ReadAsDateF('CodeEmpty', '');
        ReadAsTimeF('CodeEmpty', '');
        F.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string '''' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string '''' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldCodeWord_ResultPerMethod()
    // CLAIM: in the cell Field_CodeWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeWord.Value());
        ReadAsIntegerF('CodeWord', '');
        ReadAsDecimalF('CodeWord', '');
        ReadAsBooleanF('CodeWord', '');
        ReadAsDateF('CodeWord', '');
        ReadAsTimeF('CodeWord', '');
        F.Close();
        Observer.Expect('value', 'ABC');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''ABC'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''ABC'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldCodeNum_ResultPerMethod()
    // CLAIM: in the cell Field_CodeNum, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.CodeNum.Value());
        ReadAsIntegerF('CodeNum', '');
        ReadAsDecimalF('CodeNum', '');
        ReadAsBooleanF('CodeNum', '');
        ReadAsDateF('CodeNum', '');
        ReadAsTimeF('CodeNum', '');
        F.Close();
        Observer.Expect('value', '12');
        Observer.Expect('AsInteger', 'ok 12');
        Observer.Expect('AsDecimal', 'ok 12');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:00.011');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldInt0_ResultPerMethod()
    // CLAIM: in the cell Field_Int0, AsInteger, AsDecimal, AsDate and AsTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int0.Value());
        ReadAsIntegerF('Int0', '');
        ReadAsDecimalF('Int0', '');
        ReadAsBooleanF('Int0', '');
        ReadAsDateF('Int0', '');
        ReadAsTimeF('Int0', '');
        F.Close();
        Observer.Expect('value', '0');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldInt1_ResultPerMethod()
    // CLAIM: in the cell Field_Int1, AsInteger, AsDecimal, AsDate and AsTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int1.Value());
        ReadAsIntegerF('Int1', '');
        ReadAsDecimalF('Int1', '');
        ReadAsBooleanF('Int1', '');
        ReadAsDateF('Int1', '');
        ReadAsTimeF('Int1', '');
        F.Close();
        Observer.Expect('value', '1');
        Observer.Expect('AsInteger', 'ok 1');
        Observer.Expect('AsDecimal', 'ok 1');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok 0001-01-02');
        Observer.Expect('AsTime', 'ok 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldInt5_ResultPerMethod()
    // CLAIM: in the cell Field_Int5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int5.Value());
        ReadAsIntegerF('Int5', '');
        ReadAsDecimalF('Int5', '');
        ReadAsBooleanF('Int5', '');
        ReadAsDateF('Int5', '');
        ReadAsTimeF('Int5', '');
        F.Close();
        Observer.Expect('value', '5');
        Observer.Expect('AsInteger', 'ok 5');
        Observer.Expect('AsDecimal', 'ok 5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'The date is not valid.');
        Observer.Expect('AsDate|code', 'DateInvalid');
        Observer.Expect('AsTime', 'ok 00:00:00.004');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldBigInt5_ResultPerMethod()
    // CLAIM: in the cell Field_BigInt5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BigInt5.Value());
        ReadAsIntegerF('BigInt5', '');
        ReadAsDecimalF('BigInt5', '');
        ReadAsBooleanF('BigInt5', '');
        ReadAsDateF('BigInt5', '');
        ReadAsTimeF('BigInt5', '');
        F.Close();
        Observer.Expect('value', '5');
        Observer.Expect('AsInteger', 'ok 5');
        Observer.Expect('AsDecimal', 'ok 5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int64, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'The date is not valid.');
        Observer.Expect('AsDate|code', 'DateInvalid');
        Observer.Expect('AsTime', 'ok 00:00:00.004');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDec0_ResultPerMethod()
    // CLAIM: in the cell Field_Dec0, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec0.Value());
        ReadAsIntegerF('Dec0', '');
        ReadAsDecimalF('Dec0', '');
        ReadAsBooleanF('Dec0', '');
        ReadAsDateF('Dec0', '');
        ReadAsTimeF('Dec0', '');
        F.Close();
        Observer.Expect('value', '0.00');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Decimal, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Decimal, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDec2_ResultPerMethod()
    // CLAIM: in the cell Field_Dec2, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec2.Value());
        ReadAsIntegerF('Dec2', '');
        ReadAsDecimalF('Dec2', '');
        ReadAsBooleanF('Dec2', '');
        ReadAsDateF('Dec2', '');
        ReadAsTimeF('Dec2', '');
        F.Close();
        Observer.Expect('value', '2.00');
        Observer.Expect('AsInteger', 'ok 2');
        Observer.Expect('AsDecimal', 'ok 2');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Decimal, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Decimal, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:00.001');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDec25_ResultPerMethod()
    // CLAIM: in the cell Field_Dec25, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec25.Value());
        ReadAsIntegerF('Dec25', '');
        ReadAsDecimalF('Dec25', '');
        ReadAsBooleanF('Dec25', '');
        ReadAsDateF('Dec25', '');
        ReadAsTimeF('Dec25', '');
        F.Close();
        Observer.Expect('value', '2.50');
        Observer.Expect('AsInteger', 'ok 2');
        Observer.Expect('AsDecimal', 'ok 2.5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Decimal, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Decimal, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:00.001');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldInt1000_ResultPerMethod()
    // CLAIM: in the cell Field_Int1000, AsInteger, AsDecimal, AsDate and AsTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Int1000.Value());
        ReadAsIntegerF('Int1000', '');
        ReadAsDecimalF('Int1000', '');
        ReadAsBooleanF('Int1000', '');
        ReadAsDateF('Int1000', '');
        ReadAsTimeF('Int1000', '');
        F.Close();
        Observer.Expect('value', '1000');
        Observer.Expect('AsInteger', 'ok 1000');
        Observer.Expect('AsDecimal', 'ok 1000');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok 0001-05-14');
        Observer.Expect('AsTime', 'ok 00:00:00.999');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldIntNegative_ResultPerMethod()
    // CLAIM: in the cell Field_IntNegative, AsInteger and AsDecimal answer; AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.IntNegative.Value());
        ReadAsIntegerF('IntNegative', '');
        ReadAsDecimalF('IntNegative', '');
        ReadAsBooleanF('IntNegative', '');
        ReadAsDateF('IntNegative', '');
        ReadAsTimeF('IntNegative', '');
        F.Close();
        Observer.Expect('value', '-5');
        Observer.Expect('AsInteger', 'ok -5');
        Observer.Expect('AsDecimal', 'ok -5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'The date is not valid.');
        Observer.Expect('AsDate|code', 'DateInvalid');
        Observer.Expect('AsTime|text', 'The time is not valid.');
        Observer.Expect('AsTime|code', 'InvalidTime');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDecThousand_ResultPerMethod()
    // CLAIM: in the cell Field_DecThousand, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DecThousand.Value());
        ReadAsIntegerF('DecThousand', '');
        ReadAsDecimalF('DecThousand', '');
        ReadAsBooleanF('DecThousand', '');
        ReadAsDateF('DecThousand', '');
        ReadAsTimeF('DecThousand', '');
        F.Close();
        Observer.Expect('value', '1,234.50');
        Observer.Expect('AsInteger', 'ok 1234');
        Observer.Expect('AsDecimal', 'ok 1234.5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Decimal, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Decimal, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:01.233');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDec27_ResultPerMethod()
    // CLAIM: in the cell Field_Dec27, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec27.Value());
        ReadAsIntegerF('Dec27', '');
        ReadAsDecimalF('Dec27', '');
        ReadAsBooleanF('Dec27', '');
        ReadAsDateF('Dec27', '');
        ReadAsTimeF('Dec27', '');
        F.Close();
        Observer.Expect('value', '2.70');
        Observer.Expect('AsInteger', 'ok 3');
        Observer.Expect('AsDecimal', 'ok 2.7');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Decimal, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Decimal, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:00.002');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDec35_ResultPerMethod()
    // CLAIM: in the cell Field_Dec35, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dec35.Value());
        ReadAsIntegerF('Dec35', '');
        ReadAsDecimalF('Dec35', '');
        ReadAsBooleanF('Dec35', '');
        ReadAsDateF('Dec35', '');
        ReadAsTimeF('Dec35', '');
        F.Close();
        Observer.Expect('value', '3.50');
        Observer.Expect('AsInteger', 'ok 4');
        Observer.Expect('AsDecimal', 'ok 3.5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Decimal, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Decimal, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:00.003');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDecNegative_ResultPerMethod()
    // CLAIM: in the cell Field_DecNegative, AsInteger and AsDecimal answer; AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DecNegative.Value());
        ReadAsIntegerF('DecNegative', '');
        ReadAsDecimalF('DecNegative', '');
        ReadAsBooleanF('DecNegative', '');
        ReadAsDateF('DecNegative', '');
        ReadAsTimeF('DecNegative', '');
        F.Close();
        Observer.Expect('value', '-2.50');
        Observer.Expect('AsInteger', 'ok -2');
        Observer.Expect('AsDecimal', 'ok -2.5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Decimal, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Decimal, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The time is not valid.');
        Observer.Expect('AsTime|code', 'InvalidTime');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldBoolFalse_ResultPerMethod()
    // CLAIM: in the cell Field_BoolFalse, AsInteger, AsDecimal, AsBoolean and AsTime answer; AsDate raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BoolFalse.Value());
        ReadAsIntegerF('BoolFalse', '');
        ReadAsDecimalF('BoolFalse', '');
        ReadAsBooleanF('BoolFalse', '');
        ReadAsDateF('BoolFalse', '');
        ReadAsTimeF('BoolFalse', '');
        F.Close();
        Observer.Expect('value', 'No');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean', 'ok false');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Boolean, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldBoolTrue_ResultPerMethod()
    // CLAIM: in the cell Field_BoolTrue, AsInteger, AsDecimal, AsBoolean and AsTime answer; AsDate raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.BoolTrue.Value());
        ReadAsIntegerF('BoolTrue', '');
        ReadAsDecimalF('BoolTrue', '');
        ReadAsBooleanF('BoolTrue', '');
        ReadAsDateF('BoolTrue', '');
        ReadAsTimeF('BoolTrue', '');
        F.Close();
        Observer.Expect('value', 'Yes');
        Observer.Expect('AsInteger', 'ok 1');
        Observer.Expect('AsDecimal', 'ok 1');
        Observer.Expect('AsBoolean', 'ok true');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Boolean, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime', 'ok 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDateBlank_ResultPerMethod()
    // CLAIM: in the cell Field_DateBlank, AsDate, AsTime and AsDateTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateBlank.Value());
        ReadAsBooleanF('DateBlank', '');
        ReadAsDateF('DateBlank', '');
        ReadAsTimeF('DateBlank', '');
        ReadAsDateTimeF('DateBlank', '');
        F.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: DateTime, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Expect('AsDateTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDateSet_ResultPerMethod()
    // CLAIM: in the cell Field_DateSet, AsDate and AsDateTime answer; AsBoolean and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DateSet.Value());
        ReadAsBooleanF('DateSet', '');
        ReadAsDateF('DateSet', '');
        ReadAsTimeF('DateSet', '');
        ReadAsDateTimeF('DateSet', '');
        F.Close();
        Observer.Expect('value', '2/1/2024');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: DateTime, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok 2024-02-01');
        Observer.Expect('AsTime|text', 'The time is not valid.');
        Observer.Expect('AsTime|code', 'InvalidTime');
        Observer.Expect('AsDateTime', 'ok 2024-02-01T00:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTimeBlank_ResultPerMethod()
    // CLAIM: in the cell Field_TimeBlank, AsDate, AsTime and AsDateTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeBlank.Value());
        ReadAsBooleanF('TimeBlank', '');
        ReadAsDateF('TimeBlank', '');
        ReadAsTimeF('TimeBlank', '');
        ReadAsDateTimeF('TimeBlank', '');
        F.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: DateTime, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Expect('AsDateTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldTimeSet_ResultPerMethod()
    // CLAIM: in the cell Field_TimeSet, AsTime and AsDateTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.TimeSet.Value());
        ReadAsBooleanF('TimeSet', '');
        ReadAsDateF('TimeSet', '');
        ReadAsTimeF('TimeSet', '');
        ReadAsDateTimeF('TimeSet', '');
        F.Close();
        Observer.Expect('value', '10:20:30 AM');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: DateTime, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'The date is not valid.');
        Observer.Expect('AsDate|code', 'DateInvalid');
        Observer.Expect('AsTime', 'ok 10:20:30');
        Observer.Expect('AsDateTime', 'ok 0001-01-02T10:20:30Z');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDtBlank_ResultPerMethod()
    // CLAIM: in the cell Field_DtBlank, AsDate, AsTime and AsDateTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtBlank.Value());
        ReadAsBooleanF('DtBlank', '');
        ReadAsDateF('DtBlank', '');
        ReadAsTimeF('DtBlank', '');
        ReadAsDateTimeF('DtBlank', '');
        F.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: DateTime, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Expect('AsDateTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDtSet_ResultPerMethod()
    // CLAIM: in the cell Field_DtSet, AsDateTime answers; AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DtSet.Value());
        ReadAsBooleanF('DtSet', '');
        ReadAsDateF('DtSet', '');
        ReadAsTimeF('DtSet', '');
        ReadAsDateTimeF('DtSet', '');
        F.Close();
        Observer.Expect('value', '2/1/2024 10:20 AM');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: DateTime, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'The date is not valid.');
        Observer.Expect('AsDate|code', 'DateInvalid');
        Observer.Expect('AsTime|text', 'The time is not valid.');
        Observer.Expect('AsTime|code', 'InvalidTime');
        Observer.Expect('AsDateTime', 'ok 2024-02-01T10:20:30Z');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDur0_ResultPerMethod()
    // CLAIM: in the cell Field_Dur0, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Dur0.Value());
        ReadAsIntegerF('Dur0', '');
        ReadAsDecimalF('Dur0', '');
        ReadAsBooleanF('Dur0', '');
        ReadAsDateF('Dur0', '');
        ReadAsTimeF('Dur0', '');
        F.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavDecimal.');
        Observer.Expect('AsDecimal|code', 'Argument');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavTime.');
        Observer.Expect('AsTime|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldDurSet_ResultPerMethod()
    // CLAIM: in the cell Field_DurSet, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.DurSet.Value());
        ReadAsIntegerF('DurSet', '');
        ReadAsDecimalF('DurSet', '');
        ReadAsBooleanF('DurSet', '');
        ReadAsDateF('DurSet', '');
        ReadAsTimeF('DurSet', '');
        F.Close();
        Observer.Expect('value', '3 seconds');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavDecimal.');
        Observer.Expect('AsDecimal|code', 'Argument');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'Invalid Conversion. Source: TimeSpan, Destination: NavTime.');
        Observer.Expect('AsTime|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldOpt0_ResultPerMethod()
    // CLAIM: in the cell Field_Opt0, AsInteger, AsDecimal, AsDate and AsTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Opt0.Value());
        ReadAsIntegerF('Opt0', '');
        ReadAsDecimalF('Opt0', '');
        ReadAsBooleanF('Opt0', '');
        ReadAsDateF('Opt0', '');
        ReadAsTimeF('Opt0', '');
        F.Close();
        Observer.Expect('value', 'Zero');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldOpt1_ResultPerMethod()
    // CLAIM: in the cell Field_Opt1, AsInteger, AsDecimal, AsDate and AsTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Opt1.Value());
        ReadAsIntegerF('Opt1', '');
        ReadAsDecimalF('Opt1', '');
        ReadAsBooleanF('Opt1', '');
        ReadAsDateF('Opt1', '');
        ReadAsTimeF('Opt1', '');
        F.Close();
        Observer.Expect('value', 'One');
        Observer.Expect('AsInteger', 'ok 1');
        Observer.Expect('AsDecimal', 'ok 1');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok 0001-01-02');
        Observer.Expect('AsTime', 'ok 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldEnum0_ResultPerMethod()
    // CLAIM: in the cell Field_Enum0, AsInteger, AsDecimal, AsDate and AsTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Enum0.Value());
        ReadAsIntegerF('Enum0', '');
        ReadAsDecimalF('Enum0', '');
        ReadAsBooleanF('Enum0', '');
        ReadAsDateF('Enum0', '');
        ReadAsTimeF('Enum0', '');
        F.Close();
        Observer.Expect('value', 'Zero');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldEnum5_ResultPerMethod()
    // CLAIM: in the cell Field_Enum5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.Enum5.Value());
        ReadAsIntegerF('Enum5', '');
        ReadAsDecimalF('Enum5', '');
        ReadAsBooleanF('Enum5', '');
        ReadAsDateF('Enum5', '');
        ReadAsTimeF('Enum5', '');
        F.Close();
        Observer.Expect('value', 'Five');
        Observer.Expect('AsInteger', 'ok 5');
        Observer.Expect('AsDecimal', 'ok 5');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'The date is not valid.');
        Observer.Expect('AsDate|code', 'DateInvalid');
        Observer.Expect('AsTime', 'ok 00:00:00.004');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldGuidNull_ResultPerMethod()
    // CLAIM: in the cell Field_GuidNull, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.GuidNull.Value());
        ReadAsIntegerF('GuidNull', '');
        ReadAsDecimalF('GuidNull', '');
        ReadAsBooleanF('GuidNull', '');
        ReadAsDateF('GuidNull', '');
        ReadAsTimeF('GuidNull', '');
        F.Close();
        Observer.Expect('value', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: Guid, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'Invalid Conversion. Source: Guid, Destination: NavDecimal.');
        Observer.Expect('AsDecimal|code', 'Argument');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Guid, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Guid, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'Invalid Conversion. Source: Guid, Destination: NavTime.');
        Observer.Expect('AsTime|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldGuidSet_ResultPerMethod()
    // CLAIM: in the cell Field_GuidSet, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.GuidSet.Value());
        ReadAsIntegerF('GuidSet', '');
        ReadAsDecimalF('GuidSet', '');
        ReadAsBooleanF('GuidSet', '');
        ReadAsDateF('GuidSet', '');
        ReadAsTimeF('GuidSet', '');
        F.Close();
        Observer.Expect('value', '{11111111-2222-3333-4444-555555555555}');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: Guid, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'Invalid Conversion. Source: Guid, Destination: NavDecimal.');
        Observer.Expect('AsDecimal|code', 'Argument');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Guid, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: Guid, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'Invalid Conversion. Source: Guid, Destination: NavTime.');
        Observer.Expect('AsTime|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldFormulaEmpty_ResultPerMethod()
    // CLAIM: in the cell Field_FormulaEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.FormulaEmpty.Value());
        ReadAsIntegerF('FormulaEmpty', '');
        ReadAsDecimalF('FormulaEmpty', '');
        ReadAsBooleanF('FormulaEmpty', '');
        ReadAsDateF('FormulaEmpty', '');
        ReadAsTimeF('FormulaEmpty', '');
        F.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string '''' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string '''' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_FieldFormulaSet_ResultPerMethod()
    // CLAIM: in the cell Field_FormulaSet, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenView();
        Observer.Observe('value', F.FormulaSet.Value());
        ReadAsIntegerF('FormulaSet', '');
        ReadAsDecimalF('FormulaSet', '');
        ReadAsBooleanF('FormulaSet', '');
        ReadAsDateF('FormulaSet', '');
        ReadAsTimeF('FormulaSet', '');
        F.Close();
        Observer.Expect('value', '1D');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''1D'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''1D'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "LT ASC Row";
    begin
        Observer.Discard();
        Row.DeleteAll();
    end;

    local procedure InsertRow()
    var
        Row: Record "LT ASC Row";
    begin
        Row.Init();
        Row."No." := 'R1';
        Row.TextBlank := ' ';
        Row.TextWord := 'abc';
        Row.TextNum := '12';
        Row.TextDec := '12.5';
        Row.TextYes := 'Yes';
        Row.TextTrue := 'true';
        Row.TextDate := '2024-02-01';
        Row.TextTime := '10:20:30';
        Row.TextLocalDate := Format(DMY2Date(1, 2, 2024));
        Row.TextThousand := '1,000';
        Row.TextNegative := '-5';
        Row.TextNo := 'No';
        Row.TextZero := '0';
        Row.TextFalse := 'false';
        Row.TextTrueSpaced := ' True ';
        Row.TextIntSpaced := ' 12 ';
        Row.TextPlus := '+12';
        Row.TextBig := '2147483648';
        Row.TextExp := '1e3';
        Row.CodeWord := 'ABC';
        Row.CodeNum := '12';
        Row.Int1 := 1;
        Row.Int5 := 5;
        Row.BigInt5 := 5;
        Row.Dec2 := 2;
        Row.Dec25 := 2.5;
        Row.Int1000 := 1000;
        Row.IntNegative := -5;
        Row.DecThousand := 1234.5;
        Row.Dec27 := 2.7;
        Row.Dec35 := 3.5;
        Row.DecNegative := -2.5;
        Row.BoolTrue := true;
        Row.DateSet := DMY2Date(1, 2, 2024);
        Row.TimeSet := 102030T;
        Row.DtSet := CreateDateTime(DMY2Date(1, 2, 2024), 102030T);
        Row.DurSet := 3000;
        Row.Opt1 := 1;
        Row.Enum5 := "LT ASC Kind"::Five;
        Row.GuidSet := '{11111111-2222-3333-4444-555555555555}';
        Evaluate(Row.FormulaSet, '<1D>');
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryAsIntegerF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsInteger(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsInteger(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsInteger(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsInteger(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsInteger(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsInteger(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsInteger(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsInteger(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsInteger(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsInteger(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsInteger(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsInteger(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsInteger(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsInteger(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsInteger(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsInteger(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsInteger(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsInteger(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsInteger(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsInteger(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsInteger(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsInteger(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsInteger(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsInteger(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsInteger(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsInteger(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsInteger(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsInteger(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsInteger(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsInteger(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsInteger(), 0, 9);
            'Dec27':
                Answer := Format(F.Dec27.AsInteger(), 0, 9);
            'Dec35':
                Answer := Format(F.Dec35.AsInteger(), 0, 9);
            'DecNegative':
                Answer := Format(F.DecNegative.AsInteger(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsInteger(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsInteger(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsInteger(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsInteger(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsInteger(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsInteger(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsInteger(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsInteger(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsInteger(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsInteger(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsInteger(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDecimal(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDecimal(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsDecimal(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsDecimal(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsDecimal(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsDecimal(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsDecimal(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsDecimal(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsDecimal(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsDecimal(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsDecimal(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsDecimal(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsDecimal(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsDecimal(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsDecimal(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsDecimal(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsDecimal(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsDecimal(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsDecimal(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsDecimal(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsDecimal(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsDecimal(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsDecimal(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDecimal(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsDecimal(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsDecimal(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsDecimal(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsDecimal(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsDecimal(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsDecimal(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsDecimal(), 0, 9);
            'Dec27':
                Answer := Format(F.Dec27.AsDecimal(), 0, 9);
            'Dec35':
                Answer := Format(F.Dec35.AsDecimal(), 0, 9);
            'DecNegative':
                Answer := Format(F.DecNegative.AsDecimal(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsDecimal(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsDecimal(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsDecimal(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsDecimal(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsDecimal(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsDecimal(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsDecimal(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsDecimal(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsDecimal(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsDecimal(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsDecimal(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsBoolean(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsBoolean(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsBoolean(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsBoolean(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsBoolean(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsBoolean(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsBoolean(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsBoolean(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsBoolean(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsBoolean(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsBoolean(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsBoolean(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsBoolean(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsBoolean(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsBoolean(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsBoolean(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsBoolean(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsBoolean(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsBoolean(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsBoolean(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsBoolean(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsBoolean(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsBoolean(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsBoolean(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsBoolean(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsBoolean(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsBoolean(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsBoolean(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsBoolean(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsBoolean(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsBoolean(), 0, 9);
            'Dec27':
                Answer := Format(F.Dec27.AsBoolean(), 0, 9);
            'Dec35':
                Answer := Format(F.Dec35.AsBoolean(), 0, 9);
            'DecNegative':
                Answer := Format(F.DecNegative.AsBoolean(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsBoolean(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsBoolean(), 0, 9);
            'DateBlank':
                Answer := Format(F.DateBlank.AsBoolean(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsBoolean(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsBoolean(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsBoolean(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsBoolean(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsBoolean(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsBoolean(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsBoolean(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsBoolean(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsBoolean(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsBoolean(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsBoolean(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsBoolean(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsBoolean(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsBoolean(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDate(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDate(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsDate(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsDate(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsDate(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsDate(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsDate(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsDate(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsDate(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsDate(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsDate(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsDate(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsDate(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsDate(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsDate(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsDate(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsDate(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsDate(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsDate(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsDate(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsDate(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsDate(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsDate(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsDate(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDate(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsDate(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsDate(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsDate(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsDate(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsDate(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsDate(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsDate(), 0, 9);
            'Dec27':
                Answer := Format(F.Dec27.AsDate(), 0, 9);
            'Dec35':
                Answer := Format(F.Dec35.AsDate(), 0, 9);
            'DecNegative':
                Answer := Format(F.DecNegative.AsDate(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsDate(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsDate(), 0, 9);
            'DateBlank':
                Answer := Format(F.DateBlank.AsDate(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsDate(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsDate(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsDate(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsDate(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsDate(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsDate(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsDate(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsDate(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsDate(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsDate(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsDate(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsDate(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsDate(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsDate(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsTime(), 0, 9);
            'TextBlank':
                Answer := Format(F.TextBlank.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsTime(), 0, 9);
            'TextNum':
                Answer := Format(F.TextNum.AsTime(), 0, 9);
            'TextDec':
                Answer := Format(F.TextDec.AsTime(), 0, 9);
            'TextYes':
                Answer := Format(F.TextYes.AsTime(), 0, 9);
            'TextTrue':
                Answer := Format(F.TextTrue.AsTime(), 0, 9);
            'TextDate':
                Answer := Format(F.TextDate.AsTime(), 0, 9);
            'TextTime':
                Answer := Format(F.TextTime.AsTime(), 0, 9);
            'TextLocalDate':
                Answer := Format(F.TextLocalDate.AsTime(), 0, 9);
            'TextThousand':
                Answer := Format(F.TextThousand.AsTime(), 0, 9);
            'TextNegative':
                Answer := Format(F.TextNegative.AsTime(), 0, 9);
            'TextNo':
                Answer := Format(F.TextNo.AsTime(), 0, 9);
            'TextZero':
                Answer := Format(F.TextZero.AsTime(), 0, 9);
            'TextFalse':
                Answer := Format(F.TextFalse.AsTime(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(F.TextTrueSpaced.AsTime(), 0, 9);
            'TextIntSpaced':
                Answer := Format(F.TextIntSpaced.AsTime(), 0, 9);
            'TextPlus':
                Answer := Format(F.TextPlus.AsTime(), 0, 9);
            'TextBig':
                Answer := Format(F.TextBig.AsTime(), 0, 9);
            'TextExp':
                Answer := Format(F.TextExp.AsTime(), 0, 9);
            'CodeEmpty':
                Answer := Format(F.CodeEmpty.AsTime(), 0, 9);
            'CodeWord':
                Answer := Format(F.CodeWord.AsTime(), 0, 9);
            'CodeNum':
                Answer := Format(F.CodeNum.AsTime(), 0, 9);
            'Int0':
                Answer := Format(F.Int0.AsTime(), 0, 9);
            'Int1':
                Answer := Format(F.Int1.AsTime(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsTime(), 0, 9);
            'BigInt5':
                Answer := Format(F.BigInt5.AsTime(), 0, 9);
            'Dec0':
                Answer := Format(F.Dec0.AsTime(), 0, 9);
            'Dec2':
                Answer := Format(F.Dec2.AsTime(), 0, 9);
            'Dec25':
                Answer := Format(F.Dec25.AsTime(), 0, 9);
            'Int1000':
                Answer := Format(F.Int1000.AsTime(), 0, 9);
            'IntNegative':
                Answer := Format(F.IntNegative.AsTime(), 0, 9);
            'DecThousand':
                Answer := Format(F.DecThousand.AsTime(), 0, 9);
            'Dec27':
                Answer := Format(F.Dec27.AsTime(), 0, 9);
            'Dec35':
                Answer := Format(F.Dec35.AsTime(), 0, 9);
            'DecNegative':
                Answer := Format(F.DecNegative.AsTime(), 0, 9);
            'BoolFalse':
                Answer := Format(F.BoolFalse.AsTime(), 0, 9);
            'BoolTrue':
                Answer := Format(F.BoolTrue.AsTime(), 0, 9);
            'DateBlank':
                Answer := Format(F.DateBlank.AsTime(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsTime(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsTime(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsTime(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsTime(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsTime(), 0, 9);
            'Dur0':
                Answer := Format(F.Dur0.AsTime(), 0, 9);
            'DurSet':
                Answer := Format(F.DurSet.AsTime(), 0, 9);
            'Opt0':
                Answer := Format(F.Opt0.AsTime(), 0, 9);
            'Opt1':
                Answer := Format(F.Opt1.AsTime(), 0, 9);
            'Enum0':
                Answer := Format(F.Enum0.AsTime(), 0, 9);
            'Enum5':
                Answer := Format(F.Enum5.AsTime(), 0, 9);
            'GuidNull':
                Answer := Format(F.GuidNull.AsTime(), 0, 9);
            'GuidSet':
                Answer := Format(F.GuidSet.AsTime(), 0, 9);
            'FormulaEmpty':
                Answer := Format(F.FormulaEmpty.AsTime(), 0, 9);
            'FormulaSet':
                Answer := Format(F.FormulaSet.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateTimeF(Which: Text; var Answer: Text)
    begin
        case Which of
            'DateBlank':
                Answer := Format(F.DateBlank.AsDateTime(), 0, 9);
            'DateSet':
                Answer := Format(F.DateSet.AsDateTime(), 0, 9);
            'TimeBlank':
                Answer := Format(F.TimeBlank.AsDateTime(), 0, 9);
            'TimeSet':
                Answer := Format(F.TimeSet.AsDateTime(), 0, 9);
            'DtBlank':
                Answer := Format(F.DtBlank.AsDateTime(), 0, 9);
            'DtSet':
                Answer := Format(F.DtSet.AsDateTime(), 0, 9);
        end;
    end;

    local procedure ReadAsIntegerF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerF(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalF(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanF(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateF(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeF(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadAsDateTimeF(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateTimeF(Which, Answer) then
            Observer.Observe(Prefix + 'AsDateTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDateTime');
    end;
}
