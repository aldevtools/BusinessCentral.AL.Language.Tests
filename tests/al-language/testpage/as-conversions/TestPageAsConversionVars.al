// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: the page-variable cells.
// Result: asserted; values of run 51201456680, the same on 27.5, 28.5 and 29.0.
// Not asserted: a conversion that raises an exception no AL code catches (asserterror does not catch it either) ends the
//   test, so no test calls it: AsDateTime() on a value that is no Date, Time or DateTime (also with no row), and
//   AsInteger() and AsDecimal() on a Date, Time or DateTime value.
// Not measured: RunModal and Trap; Char, Byte, RecordId and Media controls; other numbers, texts and locales; a control
//   with OptionCaption, DecimalPlaces or AutoFormat properties; a page with triggers beyond OnOpenPage.
// BC versions: 27-29

codeunit 84389 "LT ASC Var Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        V: TestPage "LT ASC Vars";

    [Test]
    procedure TestField_As_VarTextEmpty()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextEmpty.Value());
        ReadAsIntegerV('TextEmpty', '');
        ReadAsDecimalV('TextEmpty', '');
        ReadAsBooleanV('TextEmpty', '');
        ReadAsDateV('TextEmpty', '');
        ReadAsTimeV('TextEmpty', '');
        V.Close();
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
    procedure TestField_As_VarTextBlank()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextBlank.Value());
        ReadAsIntegerV('TextBlank', '');
        ReadAsDecimalV('TextBlank', '');
        ReadAsBooleanV('TextBlank', '');
        ReadAsDateV('TextBlank', '');
        ReadAsTimeV('TextBlank', '');
        V.Close();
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
    procedure TestField_As_VarTextWord()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextWord.Value());
        ReadAsIntegerV('TextWord', '');
        ReadAsDecimalV('TextWord', '');
        ReadAsBooleanV('TextWord', '');
        ReadAsDateV('TextWord', '');
        ReadAsTimeV('TextWord', '');
        V.Close();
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
    procedure TestField_As_VarTextNum()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNum.Value());
        ReadAsIntegerV('TextNum', '');
        ReadAsDecimalV('TextNum', '');
        ReadAsBooleanV('TextNum', '');
        ReadAsDateV('TextNum', '');
        ReadAsTimeV('TextNum', '');
        V.Close();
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
    procedure TestField_As_VarTextDec()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextDec.Value());
        ReadAsIntegerV('TextDec', '');
        ReadAsDecimalV('TextDec', '');
        ReadAsBooleanV('TextDec', '');
        ReadAsDateV('TextDec', '');
        ReadAsTimeV('TextDec', '');
        V.Close();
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
    procedure TestField_As_VarTextYes()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextYes.Value());
        ReadAsIntegerV('TextYes', '');
        ReadAsDecimalV('TextYes', '');
        ReadAsBooleanV('TextYes', '');
        ReadAsDateV('TextYes', '');
        ReadAsTimeV('TextYes', '');
        V.Close();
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
    procedure TestField_As_VarTextTrue()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTrue.Value());
        ReadAsIntegerV('TextTrue', '');
        ReadAsDecimalV('TextTrue', '');
        ReadAsBooleanV('TextTrue', '');
        ReadAsDateV('TextTrue', '');
        ReadAsTimeV('TextTrue', '');
        V.Close();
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
    procedure TestField_As_VarTextDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextDate.Value());
        ReadAsIntegerV('TextDate', '');
        ReadAsDecimalV('TextDate', '');
        ReadAsBooleanV('TextDate', '');
        ReadAsDateV('TextDate', '');
        ReadAsTimeV('TextDate', '');
        V.Close();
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
    procedure TestField_As_VarTextTime()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTime.Value());
        ReadAsIntegerV('TextTime', '');
        ReadAsDecimalV('TextTime', '');
        ReadAsBooleanV('TextTime', '');
        ReadAsDateV('TextTime', '');
        ReadAsTimeV('TextTime', '');
        V.Close();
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
    procedure TestField_As_VarTextLocalDate()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextLocalDate.Value());
        ReadAsIntegerV('TextLocalDate', '');
        ReadAsDecimalV('TextLocalDate', '');
        ReadAsBooleanV('TextLocalDate', '');
        ReadAsDateV('TextLocalDate', '');
        ReadAsTimeV('TextLocalDate', '');
        V.Close();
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
    procedure TestField_As_VarTextThousand()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextThousand.Value());
        ReadAsIntegerV('TextThousand', '');
        ReadAsDecimalV('TextThousand', '');
        ReadAsBooleanV('TextThousand', '');
        ReadAsDateV('TextThousand', '');
        ReadAsTimeV('TextThousand', '');
        V.Close();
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
    procedure TestField_As_VarTextNegative()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNegative.Value());
        ReadAsIntegerV('TextNegative', '');
        ReadAsDecimalV('TextNegative', '');
        ReadAsBooleanV('TextNegative', '');
        ReadAsDateV('TextNegative', '');
        ReadAsTimeV('TextNegative', '');
        V.Close();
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
    procedure TestField_As_VarTextNo()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextNo.Value());
        ReadAsIntegerV('TextNo', '');
        ReadAsDecimalV('TextNo', '');
        ReadAsBooleanV('TextNo', '');
        ReadAsDateV('TextNo', '');
        ReadAsTimeV('TextNo', '');
        V.Close();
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
    procedure TestField_As_VarTextZero()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextZero.Value());
        ReadAsIntegerV('TextZero', '');
        ReadAsDecimalV('TextZero', '');
        ReadAsBooleanV('TextZero', '');
        ReadAsDateV('TextZero', '');
        ReadAsTimeV('TextZero', '');
        V.Close();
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
    procedure TestField_As_VarTextFalse()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextFalse.Value());
        ReadAsIntegerV('TextFalse', '');
        ReadAsDecimalV('TextFalse', '');
        ReadAsBooleanV('TextFalse', '');
        ReadAsDateV('TextFalse', '');
        ReadAsTimeV('TextFalse', '');
        V.Close();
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
    procedure TestField_As_VarTextTrueSpaced()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextTrueSpaced.Value());
        ReadAsIntegerV('TextTrueSpaced', '');
        ReadAsDecimalV('TextTrueSpaced', '');
        ReadAsBooleanV('TextTrueSpaced', '');
        ReadAsDateV('TextTrueSpaced', '');
        ReadAsTimeV('TextTrueSpaced', '');
        V.Close();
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
    procedure TestField_As_VarTextIntSpaced()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextIntSpaced.Value());
        ReadAsIntegerV('TextIntSpaced', '');
        ReadAsDecimalV('TextIntSpaced', '');
        ReadAsBooleanV('TextIntSpaced', '');
        ReadAsDateV('TextIntSpaced', '');
        ReadAsTimeV('TextIntSpaced', '');
        V.Close();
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
    procedure TestField_As_VarTextPlus()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextPlus.Value());
        ReadAsIntegerV('TextPlus', '');
        ReadAsDecimalV('TextPlus', '');
        ReadAsBooleanV('TextPlus', '');
        ReadAsDateV('TextPlus', '');
        ReadAsTimeV('TextPlus', '');
        V.Close();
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
    procedure TestField_As_VarTextBig()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextBig.Value());
        ReadAsIntegerV('TextBig', '');
        ReadAsDecimalV('TextBig', '');
        ReadAsBooleanV('TextBig', '');
        ReadAsDateV('TextBig', '');
        ReadAsTimeV('TextBig', '');
        V.Close();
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
    procedure TestField_As_VarTextExp()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TextExp.Value());
        ReadAsIntegerV('TextExp', '');
        ReadAsDecimalV('TextExp', '');
        ReadAsBooleanV('TextExp', '');
        ReadAsDateV('TextExp', '');
        ReadAsTimeV('TextExp', '');
        V.Close();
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
    procedure TestField_As_VarCodeEmpty()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeEmpty.Value());
        ReadAsIntegerV('CodeEmpty', '');
        ReadAsDecimalV('CodeEmpty', '');
        ReadAsBooleanV('CodeEmpty', '');
        ReadAsDateV('CodeEmpty', '');
        ReadAsTimeV('CodeEmpty', '');
        V.Close();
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
    procedure TestField_As_VarCodeWord()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeWord.Value());
        ReadAsIntegerV('CodeWord', '');
        ReadAsDecimalV('CodeWord', '');
        ReadAsBooleanV('CodeWord', '');
        ReadAsDateV('CodeWord', '');
        ReadAsTimeV('CodeWord', '');
        V.Close();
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
    procedure TestField_As_VarCodeNum()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.CodeNum.Value());
        ReadAsIntegerV('CodeNum', '');
        ReadAsDecimalV('CodeNum', '');
        ReadAsBooleanV('CodeNum', '');
        ReadAsDateV('CodeNum', '');
        ReadAsTimeV('CodeNum', '');
        V.Close();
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
    procedure TestField_As_VarInt0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int0.Value());
        ReadAsIntegerV('Int0', '');
        ReadAsDecimalV('Int0', '');
        ReadAsBooleanV('Int0', '');
        ReadAsDateV('Int0', '');
        ReadAsTimeV('Int0', '');
        V.Close();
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
    procedure TestField_As_VarInt1()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int1.Value());
        ReadAsIntegerV('Int1', '');
        ReadAsDecimalV('Int1', '');
        ReadAsBooleanV('Int1', '');
        ReadAsDateV('Int1', '');
        ReadAsTimeV('Int1', '');
        V.Close();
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
    procedure TestField_As_VarInt5()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int5.Value());
        ReadAsIntegerV('Int5', '');
        ReadAsDecimalV('Int5', '');
        ReadAsBooleanV('Int5', '');
        ReadAsDateV('Int5', '');
        ReadAsTimeV('Int5', '');
        V.Close();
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
    procedure TestField_As_VarBigInt5()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BigInt5.Value());
        ReadAsIntegerV('BigInt5', '');
        ReadAsDecimalV('BigInt5', '');
        ReadAsBooleanV('BigInt5', '');
        ReadAsDateV('BigInt5', '');
        ReadAsTimeV('BigInt5', '');
        V.Close();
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
    procedure TestField_As_VarDec0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec0.Value());
        ReadAsIntegerV('Dec0', '');
        ReadAsDecimalV('Dec0', '');
        ReadAsBooleanV('Dec0', '');
        ReadAsDateV('Dec0', '');
        ReadAsTimeV('Dec0', '');
        V.Close();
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
    procedure TestField_As_VarDec2()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec2.Value());
        ReadAsIntegerV('Dec2', '');
        ReadAsDecimalV('Dec2', '');
        ReadAsBooleanV('Dec2', '');
        ReadAsDateV('Dec2', '');
        ReadAsTimeV('Dec2', '');
        V.Close();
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
    procedure TestField_As_VarDec25()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dec25.Value());
        ReadAsIntegerV('Dec25', '');
        ReadAsDecimalV('Dec25', '');
        ReadAsBooleanV('Dec25', '');
        ReadAsDateV('Dec25', '');
        ReadAsTimeV('Dec25', '');
        V.Close();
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
    procedure TestField_As_VarInt1000()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Int1000.Value());
        ReadAsIntegerV('Int1000', '');
        ReadAsDecimalV('Int1000', '');
        ReadAsBooleanV('Int1000', '');
        ReadAsDateV('Int1000', '');
        ReadAsTimeV('Int1000', '');
        V.Close();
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
    procedure TestField_As_VarIntNegative()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.IntNegative.Value());
        ReadAsIntegerV('IntNegative', '');
        ReadAsDecimalV('IntNegative', '');
        ReadAsBooleanV('IntNegative', '');
        ReadAsDateV('IntNegative', '');
        ReadAsTimeV('IntNegative', '');
        V.Close();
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
    procedure TestField_As_VarDecThousand()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DecThousand.Value());
        ReadAsIntegerV('DecThousand', '');
        ReadAsDecimalV('DecThousand', '');
        ReadAsBooleanV('DecThousand', '');
        ReadAsDateV('DecThousand', '');
        ReadAsTimeV('DecThousand', '');
        V.Close();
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
    procedure TestField_As_VarBoolFalse()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BoolFalse.Value());
        ReadAsIntegerV('BoolFalse', '');
        ReadAsDecimalV('BoolFalse', '');
        ReadAsBooleanV('BoolFalse', '');
        ReadAsDateV('BoolFalse', '');
        ReadAsTimeV('BoolFalse', '');
        V.Close();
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
    procedure TestField_As_VarBoolTrue()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.BoolTrue.Value());
        ReadAsIntegerV('BoolTrue', '');
        ReadAsDecimalV('BoolTrue', '');
        ReadAsBooleanV('BoolTrue', '');
        ReadAsDateV('BoolTrue', '');
        ReadAsTimeV('BoolTrue', '');
        V.Close();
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
    procedure TestField_As_VarDateBlank()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateBlank.Value());
        ReadAsBooleanV('DateBlank', '');
        ReadAsDateV('DateBlank', '');
        ReadAsTimeV('DateBlank', '');
        ReadAsDateTimeV('DateBlank', '');
        V.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: DateTime, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Expect('AsDateTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_VarDateSet()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DateSet.Value());
        ReadAsBooleanV('DateSet', '');
        ReadAsDateV('DateSet', '');
        ReadAsTimeV('DateSet', '');
        ReadAsDateTimeV('DateSet', '');
        V.Close();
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
    procedure TestField_As_VarTimeBlank()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeBlank.Value());
        ReadAsBooleanV('TimeBlank', '');
        ReadAsDateV('TimeBlank', '');
        ReadAsTimeV('TimeBlank', '');
        ReadAsDateTimeV('TimeBlank', '');
        V.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: DateTime, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Expect('AsDateTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_VarTimeSet()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.TimeSet.Value());
        ReadAsBooleanV('TimeSet', '');
        ReadAsDateV('TimeSet', '');
        ReadAsTimeV('TimeSet', '');
        ReadAsDateTimeV('TimeSet', '');
        V.Close();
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
    procedure TestField_As_VarDtBlank()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtBlank.Value());
        ReadAsBooleanV('DtBlank', '');
        ReadAsDateV('DtBlank', '');
        ReadAsTimeV('DtBlank', '');
        ReadAsDateTimeV('DtBlank', '');
        V.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: DateTime, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Expect('AsDateTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_VarDtSet()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DtSet.Value());
        ReadAsBooleanV('DtSet', '');
        ReadAsDateV('DtSet', '');
        ReadAsTimeV('DtSet', '');
        ReadAsDateTimeV('DtSet', '');
        V.Close();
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
    procedure TestField_As_VarDur0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Dur0.Value());
        ReadAsIntegerV('Dur0', '');
        ReadAsDecimalV('Dur0', '');
        ReadAsBooleanV('Dur0', '');
        ReadAsDateV('Dur0', '');
        ReadAsTimeV('Dur0', '');
        V.Close();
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
    procedure TestField_As_VarDurSet()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.DurSet.Value());
        ReadAsIntegerV('DurSet', '');
        ReadAsDecimalV('DurSet', '');
        ReadAsBooleanV('DurSet', '');
        ReadAsDateV('DurSet', '');
        ReadAsTimeV('DurSet', '');
        V.Close();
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
    procedure TestField_As_VarOpt0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Opt0.Value());
        ReadAsIntegerV('Opt0', '');
        ReadAsDecimalV('Opt0', '');
        ReadAsBooleanV('Opt0', '');
        ReadAsDateV('Opt0', '');
        ReadAsTimeV('Opt0', '');
        V.Close();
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
    procedure TestField_As_VarOpt1()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Opt1.Value());
        ReadAsIntegerV('Opt1', '');
        ReadAsDecimalV('Opt1', '');
        ReadAsBooleanV('Opt1', '');
        ReadAsDateV('Opt1', '');
        ReadAsTimeV('Opt1', '');
        V.Close();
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
    procedure TestField_As_VarEnum0()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Enum0.Value());
        ReadAsIntegerV('Enum0', '');
        ReadAsDecimalV('Enum0', '');
        ReadAsBooleanV('Enum0', '');
        ReadAsDateV('Enum0', '');
        ReadAsTimeV('Enum0', '');
        V.Close();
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
    procedure TestField_As_VarEnum5()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.Enum5.Value());
        ReadAsIntegerV('Enum5', '');
        ReadAsDecimalV('Enum5', '');
        ReadAsBooleanV('Enum5', '');
        ReadAsDateV('Enum5', '');
        ReadAsTimeV('Enum5', '');
        V.Close();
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
    procedure TestField_As_VarGuidNull()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.GuidNull.Value());
        ReadAsIntegerV('GuidNull', '');
        ReadAsDecimalV('GuidNull', '');
        ReadAsBooleanV('GuidNull', '');
        ReadAsDateV('GuidNull', '');
        ReadAsTimeV('GuidNull', '');
        V.Close();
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
    procedure TestField_As_VarGuidSet()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.GuidSet.Value());
        ReadAsIntegerV('GuidSet', '');
        ReadAsDecimalV('GuidSet', '');
        ReadAsBooleanV('GuidSet', '');
        ReadAsDateV('GuidSet', '');
        ReadAsTimeV('GuidSet', '');
        V.Close();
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
    procedure TestField_As_VarFormulaEmpty()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.FormulaEmpty.Value());
        ReadAsIntegerV('FormulaEmpty', '');
        ReadAsDecimalV('FormulaEmpty', '');
        ReadAsBooleanV('FormulaEmpty', '');
        ReadAsDateV('FormulaEmpty', '');
        ReadAsTimeV('FormulaEmpty', '');
        V.Close();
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
    procedure TestField_As_VarFormulaSet()
    begin
        Initialize();
        V.OpenView();
        Observer.Observe('value', V.FormulaSet.Value());
        ReadAsIntegerV('FormulaSet', '');
        ReadAsDecimalV('FormulaSet', '');
        ReadAsBooleanV('FormulaSet', '');
        ReadAsDateV('FormulaSet', '');
        ReadAsTimeV('FormulaSet', '');
        V.Close();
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
        // A test that an uncatchable exception ended left its page open.
        if TryCloseV() then;
        Observer.Discard();
        Row.DeleteAll();
    end;

    [TryFunction]
    local procedure TryCloseV()
    begin
        V.Close();
    end;

    [TryFunction]
    local procedure TryAsIntegerV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsInteger(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsInteger(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsInteger(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsInteger(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsInteger(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsInteger(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsInteger(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsInteger(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsInteger(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsInteger(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsInteger(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsInteger(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsInteger(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsInteger(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsInteger(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsInteger(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsInteger(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsInteger(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsInteger(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsInteger(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsInteger(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsInteger(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsInteger(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsInteger(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsInteger(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsInteger(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsInteger(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsInteger(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsInteger(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsInteger(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsInteger(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsInteger(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsInteger(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsInteger(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsInteger(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsInteger(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsInteger(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsInteger(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsInteger(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsInteger(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsInteger(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsInteger(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsInteger(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsInteger(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsInteger(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsInteger(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsInteger(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsInteger(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDecimal(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDecimal(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsDecimal(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsDecimal(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsDecimal(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsDecimal(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsDecimal(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsDecimal(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsDecimal(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsDecimal(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsDecimal(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsDecimal(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsDecimal(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsDecimal(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsDecimal(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsDecimal(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsDecimal(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsDecimal(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsDecimal(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsDecimal(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsDecimal(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsDecimal(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDecimal(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDecimal(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsDecimal(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsDecimal(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsDecimal(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsDecimal(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsDecimal(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsDecimal(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsDecimal(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsDecimal(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsDecimal(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsDecimal(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsDecimal(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsDecimal(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsDecimal(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsDecimal(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsDecimal(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsDecimal(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsDecimal(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsDecimal(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsDecimal(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsDecimal(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsDecimal(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsDecimal(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsDecimal(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsDecimal(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsBoolean(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsBoolean(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsBoolean(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsBoolean(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsBoolean(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsBoolean(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsBoolean(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsBoolean(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsBoolean(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsBoolean(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsBoolean(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsBoolean(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsBoolean(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsBoolean(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsBoolean(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsBoolean(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsBoolean(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsBoolean(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsBoolean(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsBoolean(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsBoolean(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsBoolean(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsBoolean(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsBoolean(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsBoolean(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsBoolean(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsBoolean(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsBoolean(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsBoolean(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsBoolean(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsBoolean(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsBoolean(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsBoolean(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsBoolean(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsBoolean(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsBoolean(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsBoolean(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsBoolean(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsBoolean(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsBoolean(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsBoolean(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsBoolean(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsBoolean(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsBoolean(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsBoolean(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsBoolean(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsBoolean(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsBoolean(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDate(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDate(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsDate(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsDate(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsDate(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsDate(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsDate(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsDate(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsDate(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsDate(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsDate(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsDate(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsDate(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsDate(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsDate(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsDate(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsDate(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsDate(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsDate(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsDate(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsDate(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsDate(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDate(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsDate(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDate(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsDate(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsDate(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsDate(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsDate(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsDate(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsDate(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsDate(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsDate(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsDate(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsDate(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsDate(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsDate(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsDate(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsDate(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsDate(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsDate(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsDate(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsDate(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsDate(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsDate(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsDate(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsDate(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsDate(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsDate(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsTime(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsTime(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsTime(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsTime(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsTime(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsTime(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsTime(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsTime(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsTime(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsTime(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsTime(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsTime(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsTime(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsTime(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsTime(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsTime(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsTime(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsTime(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsTime(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsTime(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsTime(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsTime(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsTime(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsTime(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsTime(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsTime(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsTime(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsTime(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsTime(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsTime(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsTime(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsTime(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsTime(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsTime(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsTime(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsTime(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsTime(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsTime(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsTime(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsTime(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsTime(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsTime(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsTime(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsTime(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsTime(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsTime(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsTime(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsTime(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsTime(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateTimeV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDateTime(), 0, 9);
            'TextBlank':
                Answer := Format(V.TextBlank.AsDateTime(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDateTime(), 0, 9);
            'TextNum':
                Answer := Format(V.TextNum.AsDateTime(), 0, 9);
            'TextDec':
                Answer := Format(V.TextDec.AsDateTime(), 0, 9);
            'TextYes':
                Answer := Format(V.TextYes.AsDateTime(), 0, 9);
            'TextTrue':
                Answer := Format(V.TextTrue.AsDateTime(), 0, 9);
            'TextDate':
                Answer := Format(V.TextDate.AsDateTime(), 0, 9);
            'TextTime':
                Answer := Format(V.TextTime.AsDateTime(), 0, 9);
            'TextLocalDate':
                Answer := Format(V.TextLocalDate.AsDateTime(), 0, 9);
            'TextThousand':
                Answer := Format(V.TextThousand.AsDateTime(), 0, 9);
            'TextNegative':
                Answer := Format(V.TextNegative.AsDateTime(), 0, 9);
            'TextNo':
                Answer := Format(V.TextNo.AsDateTime(), 0, 9);
            'TextZero':
                Answer := Format(V.TextZero.AsDateTime(), 0, 9);
            'TextFalse':
                Answer := Format(V.TextFalse.AsDateTime(), 0, 9);
            'TextTrueSpaced':
                Answer := Format(V.TextTrueSpaced.AsDateTime(), 0, 9);
            'TextIntSpaced':
                Answer := Format(V.TextIntSpaced.AsDateTime(), 0, 9);
            'TextPlus':
                Answer := Format(V.TextPlus.AsDateTime(), 0, 9);
            'TextBig':
                Answer := Format(V.TextBig.AsDateTime(), 0, 9);
            'TextExp':
                Answer := Format(V.TextExp.AsDateTime(), 0, 9);
            'CodeEmpty':
                Answer := Format(V.CodeEmpty.AsDateTime(), 0, 9);
            'CodeWord':
                Answer := Format(V.CodeWord.AsDateTime(), 0, 9);
            'CodeNum':
                Answer := Format(V.CodeNum.AsDateTime(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDateTime(), 0, 9);
            'Int1':
                Answer := Format(V.Int1.AsDateTime(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDateTime(), 0, 9);
            'BigInt5':
                Answer := Format(V.BigInt5.AsDateTime(), 0, 9);
            'Dec0':
                Answer := Format(V.Dec0.AsDateTime(), 0, 9);
            'Dec2':
                Answer := Format(V.Dec2.AsDateTime(), 0, 9);
            'Dec25':
                Answer := Format(V.Dec25.AsDateTime(), 0, 9);
            'Int1000':
                Answer := Format(V.Int1000.AsDateTime(), 0, 9);
            'IntNegative':
                Answer := Format(V.IntNegative.AsDateTime(), 0, 9);
            'DecThousand':
                Answer := Format(V.DecThousand.AsDateTime(), 0, 9);
            'BoolFalse':
                Answer := Format(V.BoolFalse.AsDateTime(), 0, 9);
            'BoolTrue':
                Answer := Format(V.BoolTrue.AsDateTime(), 0, 9);
            'DateBlank':
                Answer := Format(V.DateBlank.AsDateTime(), 0, 9);
            'DateSet':
                Answer := Format(V.DateSet.AsDateTime(), 0, 9);
            'TimeBlank':
                Answer := Format(V.TimeBlank.AsDateTime(), 0, 9);
            'TimeSet':
                Answer := Format(V.TimeSet.AsDateTime(), 0, 9);
            'DtBlank':
                Answer := Format(V.DtBlank.AsDateTime(), 0, 9);
            'DtSet':
                Answer := Format(V.DtSet.AsDateTime(), 0, 9);
            'Dur0':
                Answer := Format(V.Dur0.AsDateTime(), 0, 9);
            'DurSet':
                Answer := Format(V.DurSet.AsDateTime(), 0, 9);
            'Opt0':
                Answer := Format(V.Opt0.AsDateTime(), 0, 9);
            'Opt1':
                Answer := Format(V.Opt1.AsDateTime(), 0, 9);
            'Enum0':
                Answer := Format(V.Enum0.AsDateTime(), 0, 9);
            'Enum5':
                Answer := Format(V.Enum5.AsDateTime(), 0, 9);
            'GuidNull':
                Answer := Format(V.GuidNull.AsDateTime(), 0, 9);
            'GuidSet':
                Answer := Format(V.GuidSet.AsDateTime(), 0, 9);
            'FormulaEmpty':
                Answer := Format(V.FormulaEmpty.AsDateTime(), 0, 9);
            'FormulaSet':
                Answer := Format(V.FormulaSet.AsDateTime(), 0, 9);
        end;
    end;

    local procedure ReadAsIntegerV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerV(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalV(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanV(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateV(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeV(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    local procedure ReadAsDateTimeV(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateTimeV(Which, Answer) then
            Observer.Observe(Prefix + 'AsDateTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDateTime');
    end;
}
