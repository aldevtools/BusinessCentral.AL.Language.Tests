// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: read-only, BlankZero and expression controls; OpenEdit, OpenNew and after SetValue; page variables on a host page; a page variable and a table
//   field on a part; a list repeater with a row and without one.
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

codeunit 84391 "LT ASC Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        O: TestPage "LT ASC Other";
        V: TestPage "LT ASC Vars";
        H: TestPage "LT ASC Host";
        L: TestPage "LT ASC List";
        F: TestPage "LT ASC Fields";

    [Test]
    procedure TestField_As_OtherRoTextEmpty_ResultPerMethod()
    // CLAIM: in the cell Other_RoTextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.RoTextEmpty.Value());
        ReadAsIntegerO('RoTextEmpty', '');
        ReadAsDecimalO('RoTextEmpty', '');
        ReadAsBooleanO('RoTextEmpty', '');
        ReadAsDateO('RoTextEmpty', '');
        ReadAsTimeO('RoTextEmpty', '');
        O.Close();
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
    procedure TestField_As_OtherRoInt5_ResultPerMethod()
    // CLAIM: in the cell Other_RoInt5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.RoInt5.Value());
        ReadAsIntegerO('RoInt5', '');
        ReadAsDecimalO('RoInt5', '');
        ReadAsBooleanO('RoInt5', '');
        ReadAsDateO('RoInt5', '');
        ReadAsTimeO('RoInt5', '');
        O.Close();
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
    procedure TestField_As_OtherBzInt0_ResultPerMethod()
    // CLAIM: in the cell Other_BzInt0, AsInteger, AsDecimal, AsDate and AsTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.BzInt0.Value());
        ReadAsIntegerO('BzInt0', '');
        ReadAsDecimalO('BzInt0', '');
        ReadAsBooleanO('BzInt0', '');
        ReadAsDateO('BzInt0', '');
        ReadAsTimeO('BzInt0', '');
        O.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_OtherBzDec0_ResultPerMethod()
    // CLAIM: in the cell Other_BzDec0, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.BzDec0.Value());
        ReadAsIntegerO('BzDec0', '');
        ReadAsDecimalO('BzDec0', '');
        ReadAsBooleanO('BzDec0', '');
        ReadAsDateO('BzDec0', '');
        ReadAsTimeO('BzDec0', '');
        O.Close();
        Observer.Expect('value', '');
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
    procedure TestField_As_OtherExprText_ResultPerMethod()
    // CLAIM: in the cell Other_ExprText, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.ExprText.Value());
        ReadAsIntegerO('ExprText', '');
        ReadAsDecimalO('ExprText', '');
        ReadAsBooleanO('ExprText', '');
        ReadAsDateO('ExprText', '');
        ReadAsTimeO('ExprText', '');
        O.Close();
        Observer.Expect('value', 'a');
        Observer.Expect('AsInteger|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('AsInteger|code', 'Argument');
        Observer.Expect('AsDecimal|text', 'The input string ''a'' was not in a correct format.');
        Observer.Expect('AsDecimal|code', 'AL:Format');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('AsDate|code', 'Argument');
        Observer.Expect('AsTime|text', 'The input string ''a'' was not in a correct format.');
        Observer.Expect('AsTime|code', 'AL:Format');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_OtherExprInt_ResultPerMethod()
    // CLAIM: in the cell Other_ExprInt, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        O.OpenView();
        Observer.Observe('value', O.ExprInt.Value());
        ReadAsIntegerO('ExprInt', '');
        ReadAsDecimalO('ExprInt', '');
        ReadAsBooleanO('ExprInt', '');
        ReadAsDateO('ExprInt', '');
        ReadAsTimeO('ExprInt', '');
        O.Close();
        Observer.Expect('value', '6');
        Observer.Expect('AsInteger', 'ok 6');
        Observer.Expect('AsDecimal', 'ok 6');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'The date is not valid.');
        Observer.Expect('AsDate|code', 'DateInvalid');
        Observer.Expect('AsTime', 'ok 00:00:00.005');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_OpenEditTextEmpty_ResultPerMethod()
    // CLAIM: in the cell OpenEdit_TextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        V.OpenEdit();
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
    procedure TestField_As_OpenNewTextEmpty_ResultPerMethod()
    // CLAIM: in the cell OpenNew_TextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.TextEmpty.Value());
        ReadAsIntegerH('TextEmpty', '');
        ReadAsDecimalH('TextEmpty', '');
        ReadAsBooleanH('TextEmpty', '');
        ReadAsDateH('TextEmpty', '');
        ReadAsTimeH('TextEmpty', '');
        H.Close();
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
    procedure TestField_As_OpenEditFieldTextEmpty_ResultPerMethod()
    // CLAIM: in the cell OpenEditField_TextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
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
    procedure TestField_As_OpenNewFieldTextEmpty_ResultPerMethod()
    // CLAIM: in the cell OpenNewField_TextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        F.OpenNew();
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
    procedure TestField_As_OpenEditTextWord_ResultPerMethod()
    // CLAIM: in the cell OpenEdit_TextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        V.OpenEdit();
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
    procedure TestField_As_OpenNewTextWord_ResultPerMethod()
    // CLAIM: in the cell OpenNew_TextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.TextWord.Value());
        ReadAsIntegerH('TextWord', '');
        ReadAsDecimalH('TextWord', '');
        ReadAsBooleanH('TextWord', '');
        ReadAsDateH('TextWord', '');
        ReadAsTimeH('TextWord', '');
        H.Close();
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
    procedure TestField_As_OpenEditFieldTextWord_ResultPerMethod()
    // CLAIM: in the cell OpenEditField_TextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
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
    procedure TestField_As_OpenNewFieldTextWord_ResultPerMethod()
    // CLAIM: in the cell OpenNewField_TextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.TextWord.Value());
        ReadAsIntegerF('TextWord', '');
        ReadAsDecimalF('TextWord', '');
        ReadAsBooleanF('TextWord', '');
        ReadAsDateF('TextWord', '');
        ReadAsTimeF('TextWord', '');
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
    procedure TestField_As_OpenEditInt5_ResultPerMethod()
    // CLAIM: in the cell OpenEdit_Int5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        V.OpenEdit();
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
    procedure TestField_As_OpenNewInt5_ResultPerMethod()
    // CLAIM: in the cell OpenNew_Int5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        H.OpenNew();
        Observer.Observe('value', H.Int5.Value());
        ReadAsIntegerH('Int5', '');
        ReadAsDecimalH('Int5', '');
        ReadAsBooleanH('Int5', '');
        ReadAsDateH('Int5', '');
        ReadAsTimeH('Int5', '');
        H.Close();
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
    procedure TestField_As_OpenEditFieldInt5_ResultPerMethod()
    // CLAIM: in the cell OpenEditField_Int5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        F.OpenEdit();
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
    procedure TestField_As_OpenNewFieldInt5_ResultPerMethod()
    // CLAIM: in the cell OpenNewField_Int5, AsInteger, AsDecimal, AsDate and AsTime answer; AsBoolean raises with the values below.
    begin
        Initialize();
        F.OpenNew();
        Observer.Observe('value', F.Int5.Value());
        ReadAsIntegerF('Int5', '');
        ReadAsDecimalF('Int5', '');
        ReadAsBooleanF('Int5', '');
        ReadAsDateF('Int5', '');
        ReadAsTimeF('Int5', '');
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
    procedure TestField_As_SetValueTextEmpty_ResultPerMethod()
    // CLAIM: in the cell SetValue_TextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        V.OpenEdit();
        V.TextEmpty.SetValue('abc');
        Observer.Observe('value', V.TextEmpty.Value());
        ReadAsIntegerV('TextEmpty', '');
        ReadAsDecimalV('TextEmpty', '');
        ReadAsBooleanV('TextEmpty', '');
        ReadAsDateV('TextEmpty', '');
        ReadAsTimeV('TextEmpty', '');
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
    procedure TestField_As_SetValueTextWord_ResultPerMethod()
    // CLAIM: in the cell SetValue_TextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        V.OpenEdit();
        V.TextWord.SetValue('');
        Observer.Observe('value', V.TextWord.Value());
        ReadAsIntegerV('TextWord', '');
        ReadAsDecimalV('TextWord', '');
        ReadAsBooleanV('TextWord', '');
        ReadAsDateV('TextWord', '');
        ReadAsTimeV('TextWord', '');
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
    procedure TestField_As_SetValueInt0_ResultPerMethod()
    // CLAIM: in the cell SetValue_Int0, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        V.OpenEdit();
        V.Int0.SetValue(7);
        Observer.Observe('value', V.Int0.Value());
        ReadAsIntegerV('Int0', '');
        ReadAsDecimalV('Int0', '');
        ReadAsBooleanV('Int0', '');
        ReadAsDateV('Int0', '');
        ReadAsTimeV('Int0', '');
        V.Close();
        Observer.Expect('value', '7');
        Observer.Expect('AsInteger', 'ok 7');
        Observer.Expect('AsDecimal', 'ok 7');
        Observer.Expect('AsBoolean|text', 'Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Observer.Expect('AsBoolean|code', 'Argument');
        Observer.Expect('AsDate|text', 'The date is not valid.');
        Observer.Expect('AsDate|code', 'DateInvalid');
        Observer.Expect('AsTime', 'ok 00:00:00.006');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_SetValueTextEmptyNum_ResultPerMethod()
    // CLAIM: in the cell SetValue_TextEmpty_Num, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        V.OpenEdit();
        V.TextEmpty.SetValue('12');
        Observer.Observe('value', V.TextEmpty.Value());
        ReadAsIntegerV('TextEmpty', '');
        ReadAsDecimalV('TextEmpty', '');
        ReadAsBooleanV('TextEmpty', '');
        ReadAsDateV('TextEmpty', '');
        ReadAsTimeV('TextEmpty', '');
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
    procedure TestField_As_HostTextEmpty_ResultPerMethod()
    // CLAIM: in the cell Host_TextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.TextEmpty.Value());
        ReadAsIntegerH('TextEmpty', '');
        ReadAsDecimalH('TextEmpty', '');
        ReadAsBooleanH('TextEmpty', '');
        ReadAsDateH('TextEmpty', '');
        ReadAsTimeH('TextEmpty', '');
        H.Close();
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
    procedure TestField_As_HostTextWord_ResultPerMethod()
    // CLAIM: in the cell Host_TextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.TextWord.Value());
        ReadAsIntegerH('TextWord', '');
        ReadAsDecimalH('TextWord', '');
        ReadAsBooleanH('TextWord', '');
        ReadAsDateH('TextWord', '');
        ReadAsTimeH('TextWord', '');
        H.Close();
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
    procedure TestField_As_HostInt5_ResultPerMethod()
    // CLAIM: in the cell Host_Int5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.Int5.Value());
        ReadAsIntegerH('Int5', '');
        ReadAsDecimalH('Int5', '');
        ReadAsBooleanH('Int5', '');
        ReadAsDateH('Int5', '');
        ReadAsTimeH('Int5', '');
        H.Close();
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
    procedure TestField_As_HostPartTextEmpty_ResultPerMethod()
    // CLAIM: in the cell Host_PartTextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.TextEmpty.Value());
        ReadAsIntegerH('PartTextEmpty', '');
        ReadAsDecimalH('PartTextEmpty', '');
        ReadAsBooleanH('PartTextEmpty', '');
        ReadAsDateH('PartTextEmpty', '');
        ReadAsTimeH('PartTextEmpty', '');
        H.Close();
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
    procedure TestField_As_HostPartTextWord_ResultPerMethod()
    // CLAIM: in the cell Host_PartTextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.TextWord.Value());
        ReadAsIntegerH('PartTextWord', '');
        ReadAsDecimalH('PartTextWord', '');
        ReadAsBooleanH('PartTextWord', '');
        ReadAsDateH('PartTextWord', '');
        ReadAsTimeH('PartTextWord', '');
        H.Close();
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
    procedure TestField_As_HostPartInt5_ResultPerMethod()
    // CLAIM: in the cell Host_PartInt5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.VarPart.Int5.Value());
        ReadAsIntegerH('PartInt5', '');
        ReadAsDecimalH('PartInt5', '');
        ReadAsBooleanH('PartInt5', '');
        ReadAsDateH('PartInt5', '');
        ReadAsTimeH('PartInt5', '');
        H.Close();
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
    procedure TestField_As_HostLinkTextEmpty_ResultPerMethod()
    // CLAIM: in the cell Host_LinkTextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.TextEmpty.Value());
        ReadAsIntegerH('LinkTextEmpty', '');
        ReadAsDecimalH('LinkTextEmpty', '');
        ReadAsBooleanH('LinkTextEmpty', '');
        ReadAsDateH('LinkTextEmpty', '');
        ReadAsTimeH('LinkTextEmpty', '');
        H.Close();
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
    procedure TestField_As_HostLinkTextWord_ResultPerMethod()
    // CLAIM: in the cell Host_LinkTextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.TextWord.Value());
        ReadAsIntegerH('LinkTextWord', '');
        ReadAsDecimalH('LinkTextWord', '');
        ReadAsBooleanH('LinkTextWord', '');
        ReadAsDateH('LinkTextWord', '');
        ReadAsTimeH('LinkTextWord', '');
        H.Close();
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
    procedure TestField_As_HostLinkInt5_ResultPerMethod()
    // CLAIM: in the cell Host_LinkInt5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        H.OpenView();
        Observer.Observe('value', H.FieldPart.Int5.Value());
        ReadAsIntegerH('LinkInt5', '');
        ReadAsDecimalH('LinkInt5', '');
        ReadAsBooleanH('LinkInt5', '');
        ReadAsDateH('LinkInt5', '');
        ReadAsTimeH('LinkInt5', '');
        H.Close();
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
    procedure TestField_As_ListTextEmpty_ResultPerMethod()
    // CLAIM: in the cell List_TextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.TextEmpty.Value());
        ReadAsIntegerL('TextEmpty', '');
        ReadAsDecimalL('TextEmpty', '');
        ReadAsBooleanL('TextEmpty', '');
        ReadAsDateL('TextEmpty', '');
        ReadAsTimeL('TextEmpty', '');
        L.Close();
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
    procedure TestField_As_ListTextWord_ResultPerMethod()
    // CLAIM: in the cell List_TextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime raise with the values below.
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.TextWord.Value());
        ReadAsIntegerL('TextWord', '');
        ReadAsDecimalL('TextWord', '');
        ReadAsBooleanL('TextWord', '');
        ReadAsDateL('TextWord', '');
        ReadAsTimeL('TextWord', '');
        L.Close();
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
    procedure TestField_As_ListInt5_ResultPerMethod()
    // CLAIM: in the cell List_Int5, AsInteger, AsDecimal and AsTime answer; AsBoolean and AsDate raise with the values below.
    begin
        Initialize();
        InsertRow();
        L.OpenView();
        Observer.Observe('value', L.Int5.Value());
        ReadAsIntegerL('Int5', '');
        ReadAsDecimalL('Int5', '');
        ReadAsBooleanL('Int5', '');
        ReadAsDateL('Int5', '');
        ReadAsTimeL('Int5', '');
        L.Close();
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
    procedure TestField_As_EmptyListTextEmpty_ResultPerMethod()
    // CLAIM: in the cell EmptyList_TextEmpty, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime answer with the values below.
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.TextEmpty.Value());
        ReadAsIntegerL('TextEmpty', '');
        ReadAsDecimalL('TextEmpty', '');
        ReadAsBooleanL('TextEmpty', '');
        ReadAsDateL('TextEmpty', '');
        ReadAsTimeL('TextEmpty', '');
        L.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean', 'ok false');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_EmptyListTextWord_ResultPerMethod()
    // CLAIM: in the cell EmptyList_TextWord, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime answer with the values below.
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.TextWord.Value());
        ReadAsIntegerL('TextWord', '');
        ReadAsDecimalL('TextWord', '');
        ReadAsBooleanL('TextWord', '');
        ReadAsDateL('TextWord', '');
        ReadAsTimeL('TextWord', '');
        L.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean', 'ok false');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_As_EmptyListInt5_ResultPerMethod()
    // CLAIM: in the cell EmptyList_Int5, AsInteger, AsDecimal, AsBoolean, AsDate and AsTime answer with the values below.
    begin
        Initialize();
        L.OpenView();
        Observer.Observe('value', L.Int5.Value());
        ReadAsIntegerL('Int5', '');
        ReadAsDecimalL('Int5', '');
        ReadAsBooleanL('Int5', '');
        ReadAsDateL('Int5', '');
        ReadAsTimeL('Int5', '');
        L.Close();
        Observer.Expect('value', '');
        Observer.Expect('AsInteger', 'ok 0');
        Observer.Expect('AsDecimal', 'ok 0');
        Observer.Expect('AsBoolean', 'ok false');
        Observer.Expect('AsDate', 'ok ');
        Observer.Expect('AsTime', 'ok ');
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
    local procedure TryAsIntegerO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsInteger(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsInteger(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsInteger(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsInteger(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsInteger(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsDecimal(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsDecimal(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsDecimal(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsDecimal(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsDecimal(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsBoolean(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsBoolean(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsBoolean(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsBoolean(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsBoolean(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsDate(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsDate(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsDate(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsDate(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsDate(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeO(Which: Text; var Answer: Text)
    begin
        case Which of
            'RoTextEmpty':
                Answer := Format(O.RoTextEmpty.AsTime(), 0, 9);
            'RoInt5':
                Answer := Format(O.RoInt5.AsTime(), 0, 9);
            'BzInt0':
                Answer := Format(O.BzInt0.AsTime(), 0, 9);
            'BzDec0':
                Answer := Format(O.BzDec0.AsTime(), 0, 9);
            'ExprText':
                Answer := Format(O.ExprText.AsTime(), 0, 9);
            'ExprInt':
                Answer := Format(O.ExprInt.AsTime(), 0, 9);
        end;
    end;

    local procedure ReadAsIntegerO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerO(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalO(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanO(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateO(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeO(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeO(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    [TryFunction]
    local procedure TryAsIntegerV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsInteger(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDecimal(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsBoolean(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsDate(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsDate(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeV(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(V.TextEmpty.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(V.TextWord.AsTime(), 0, 9);
            'Int0':
                Answer := Format(V.Int0.AsTime(), 0, 9);
            'Int5':
                Answer := Format(V.Int5.AsTime(), 0, 9);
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

    [TryFunction]
    local procedure TryAsIntegerH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsInteger(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsInteger(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsInteger(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsInteger(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsInteger(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsInteger(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsDecimal(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsDecimal(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsDecimal(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsDecimal(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsDecimal(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsDecimal(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsBoolean(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsBoolean(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsBoolean(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsBoolean(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsBoolean(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsBoolean(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsDate(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsDate(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsDate(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsDate(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsDate(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsDate(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsDate(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeH(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(H.TextEmpty.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(H.TextWord.AsTime(), 0, 9);
            'Int5':
                Answer := Format(H.Int5.AsTime(), 0, 9);
            'PartTextEmpty':
                Answer := Format(H.VarPart.TextEmpty.AsTime(), 0, 9);
            'PartTextWord':
                Answer := Format(H.VarPart.TextWord.AsTime(), 0, 9);
            'PartInt5':
                Answer := Format(H.VarPart.Int5.AsTime(), 0, 9);
            'LinkTextEmpty':
                Answer := Format(H.FieldPart.TextEmpty.AsTime(), 0, 9);
            'LinkTextWord':
                Answer := Format(H.FieldPart.TextWord.AsTime(), 0, 9);
            'LinkInt5':
                Answer := Format(H.FieldPart.Int5.AsTime(), 0, 9);
        end;
    end;

    local procedure ReadAsIntegerH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerH(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalH(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanH(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateH(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeH(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeH(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    [TryFunction]
    local procedure TryAsIntegerL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsDate(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeL(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(L.TextEmpty.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(L.TextWord.AsTime(), 0, 9);
            'Int5':
                Answer := Format(L.Int5.AsTime(), 0, 9);
        end;
    end;

    local procedure ReadAsIntegerL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsIntegerL(Which, Answer) then
            Observer.Observe(Prefix + 'AsInteger', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsInteger');
    end;

    local procedure ReadAsDecimalL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDecimalL(Which, Answer) then
            Observer.Observe(Prefix + 'AsDecimal', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDecimal');
    end;

    local procedure ReadAsBooleanL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsBooleanL(Which, Answer) then
            Observer.Observe(Prefix + 'AsBoolean', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsBoolean');
    end;

    local procedure ReadAsDateL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsDateL(Which, Answer) then
            Observer.Observe(Prefix + 'AsDate', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsDate');
    end;

    local procedure ReadAsTimeL(Which: Text; Prefix: Text)
    var
        Answer: Text;
    begin
        if TryAsTimeL(Which, Answer) then
            Observer.Observe(Prefix + 'AsTime', 'ok ' + Answer)
        else
            Observer.ObserveError(Prefix + 'AsTime');
    end;

    [TryFunction]
    local procedure TryAsIntegerF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsInteger(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsInteger(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDecimalF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDecimal(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDecimal(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsBooleanF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsBoolean(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsBoolean(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsDateF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsDate(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsDate(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryAsTimeF(Which: Text; var Answer: Text)
    begin
        case Which of
            'TextEmpty':
                Answer := Format(F.TextEmpty.AsTime(), 0, 9);
            'TextWord':
                Answer := Format(F.TextWord.AsTime(), 0, 9);
            'Int5':
                Answer := Format(F.Int5.AsTime(), 0, 9);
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
}
