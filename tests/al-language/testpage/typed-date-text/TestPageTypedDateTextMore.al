// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); the table and the card of TestPageTypedDateText.al
// Area: more texts given to TestPage SetValue on a DateTime or a Date control, next to the forms of TestPageTypedDateText.al, texts in a Variant, and
//   GlobalLanguage 1031.
// Facts:
//   - Three or more digits for a month, day, hour or minute are grouped in another way (02/004/27 is 27 February of the year 4).
//   - An hour alone, four digits, six digits for the date and a date without a year (this year) are read; words that name no date and
//     a text after the time are refused. A time after T is dropped (02/04/27T17:06 is midnight).
//   - A Date control drops a time after the date.
//   - A number alone is that day of the current month. A date without a year is read with every separator, and so are the forms above
//     with - or . in place of /.
//   - A day that does not exist, or a minute or second of 60, wins over an hour 13 to 23 with PM: "can't be evaluated into type DateTime".
//   - A Variant that holds a Text or a Code is not read as typed text: every text tried is refused, with Evaluate:Conversion from BC 28 on and
//     with the .NET conversion error (code Conversion) on BC 27.
//   - Under GlobalLanguage 1031 the same dates and times are read, month first, but t, today, w and workdate are refused, and h, a and
//     arbeitsdatum are read. The refusal is in German.
// Not measured: other GlobalLanguages; under 1031 only the texts of its tests; a Variant on a page part or a request page.
// Probe: written against BC 28.5 and 27.5; the values were observed on BC and converted, never typed by hand.
// BC versions: 27.5+

codeunit 79172 "TP DateTime Text More Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure DateTimeControl_SetValue_OtherTextAfterDate_PerText()
    begin
        Initialize();
        TryVar('02/04/27 noon');
        TryVar('02/04/27 1706');
        TryVar('02/04/27 5');
        TryVar('02/04/27T17:06');
        TryVar('02/04/27 05:06 PM x');
        Observer.Expect('02/04/27 noon|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 noon'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 noon" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 noon|code', 'TestValidation');
        Observer.Expect('02/04/27 noon|value', '');
        Observer.Expect('02/04/27 noon|stored', '');
        Observer.Expect('02/04/27 1706|ok', 'Yes');
        Observer.Expect('02/04/27 1706|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 1706|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27 5|ok', 'Yes');
        Observer.Expect('02/04/27 5|value', '2/4/2027 5:00 AM');
        Observer.Expect('02/04/27 5|stored', '2027-02-04 05:00:00');
        Observer.Expect('02/04/27T17:06|ok', 'Yes');
        Observer.Expect('02/04/27T17:06|value', '2/4/2027 12:00 AM');
        Observer.Expect('02/04/27T17:06|stored', '2027-02-04 00:00:00');
        Observer.Expect('02/04/27 05:06 PM x|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 05:06 PM x'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 05:06 PM x" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 05:06 PM x|code', 'TestValidation');
        Observer.Expect('02/04/27 05:06 PM x|value', '');
        Observer.Expect('02/04/27 05:06 PM x|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_MonthOrDayOfThreeDigits_ReadInPairs()
    begin
        Initialize();
        TryVar('02/004/27 05:06 PM');
        TryVar('002/04/27 05:06 PM');
        TryVar('002/04/2027 05:06 PM');
        TryVar('02/04/27 005:06 PM');
        TryVar('2/4/27 5:006 PM');
        Observer.Expect('02/004/27 05:06 PM|ok', 'Yes');
        Observer.Expect('02/004/27 05:06 PM|value', '2/27/0004 5:06 PM');
        Observer.Expect('02/004/27 05:06 PM|stored', '0004-02-27 17:06:00');
        Observer.Expect('002/04/27 05:06 PM|ok', 'Yes');
        Observer.Expect('002/04/27 05:06 PM|value', '4/27/0002 5:06 PM');
        Observer.Expect('002/04/27 05:06 PM|stored', '0002-04-27 17:06:00');
        Observer.Expect('002/04/2027 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''002/04/2...05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "002/04/2027 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('002/04/2027 05:06 PM|code', 'TestValidation');
        Observer.Expect('002/04/2027 05:06 PM|value', '');
        Observer.Expect('002/04/2027 05:06 PM|stored', '');
        Observer.Expect('02/04/27 005:06 PM|ok', 'Yes');
        Observer.Expect('02/04/27 005:06 PM|value', '2/4/2027 12:05 PM');
        Observer.Expect('02/04/27 005:06 PM|stored', '2027-02-04 12:05:06');
        Observer.Expect('2/4/27 5:006 PM|ok', 'Yes');
        Observer.Expect('2/4/27 5:006 PM|value', '2/4/2027 5:00 PM');
        Observer.Expect('2/4/27 5:006 PM|stored', '2027-02-04 17:00:06');
        Observer.Verify();
    end;

    [Test]
    procedure DateControl_SetValue_TimeAfterDate_Dropped()
    begin
        Initialize();
        TryDate('02/04/27 05:06 PM');
        TryDate('02/04/2027 05:06 PM');
        TryDate('02/04/27 17:06');
        Observer.Expect('02/04/27 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06 PM|value', '2/4/2027');
        Observer.Expect('02/04/27 05:06 PM|stored', '2027-02-04');
        Observer.Expect('02/04/2027 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/2027 05:06 PM|value', '2/4/2027');
        Observer.Expect('02/04/2027 05:06 PM|stored', '2027-02-04');
        Observer.Expect('02/04/27 17:06|ok', 'Yes');
        Observer.Expect('02/04/27 17:06|value', '2/4/2027');
        Observer.Expect('02/04/27 17:06|stored', '2027-02-04');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_HourAloneOrP_Accepted()
    begin
        Initialize();
        TryVar('02/04/27 5 PM');
        TryVar('02/04/27 5:06 P');
        Observer.Expect('02/04/27 5 PM|ok', 'Yes');
        Observer.Expect('02/04/27 5 PM|value', '2/4/2027 5:00 PM');
        Observer.Expect('02/04/27 5 PM|stored', '2027-02-04 17:00:00');
        Observer.Expect('02/04/27 5:06 P|ok', 'Yes');
        Observer.Expect('02/04/27 5:06 P|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 5:06 P|stored', '2027-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_SixDigitsOrMixedSeparators_Accepted()
    begin
        Initialize();
        TryVar('020427 05:06 PM');
        TryVar('02/04-27 05:06 PM');
        Observer.Expect('020427 05:06 PM|ok', 'Yes');
        Observer.Expect('020427 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('020427 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04-27 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04-27 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04-27 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_NoYear_IsThisYear()
    begin
        Initialize();
        TryRelative('02/04 05:06 PM');
        Observer.Expect('02/04 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04 05:06 PM|stored', '<this year>-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_WordsThatAreNoDate_Refused()
    begin
        Initialize();
        TryVar('noon');
        TryVar('now');
        TryVar('not a datetime');
        Observer.Expect('noon|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''noon'' is not an acceptable value for ''DtVarCtl''. The value "noon" can''t be evaluated into type DateTime.''');
        Observer.Expect('noon|code', 'TestValidation');
        Observer.Expect('noon|value', '');
        Observer.Expect('noon|stored', '');
        Observer.Expect('now|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''now'' is not an acceptable value for ''DtVarCtl''. The value "now" can''t be evaluated into type DateTime.''');
        Observer.Expect('now|code', 'TestValidation');
        Observer.Expect('now|value', '');
        Observer.Expect('now|stored', '');
        Observer.Expect('not a datetime|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''not a datetime'' is not an acceptable value for ''DtVarCtl''. The value "not a datetime" can''t be evaluated into type DateTime.''');
        Observer.Expect('not a datetime|code', 'TestValidation');
        Observer.Expect('not a datetime|value', '');
        Observer.Expect('not a datetime|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_FirstDayWithATime_Kept()
    begin
        Initialize();
        TryVar('1/1/0001 5:06 PM');
        Observer.Expect('1/1/0001 5:06 PM|ok', 'Yes');
        Observer.Expect('1/1/0001 5:06 PM|value', '1/1/0001 5:06 PM');
        Observer.Expect('1/1/0001 5:06 PM|stored', ' 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetValueOnCard_WordAfterDate_Refused()
    begin
        Initialize();
        TryField('02/04/27 noon');
        Observer.Expect('02/04/27 noon|text', 'Validation error for Field: DtCtl,  Message = ''Your entry of ''02/04/27 noon'' is not an acceptable value for ''Dt''. The value "02/04/27 noon" can''t be evaluated into type DateTime. (Select Refresh to discard errors)''');
        Observer.Expect('02/04/27 noon|code', 'TestValidation');
        Observer.Expect('02/04/27 noon|value', '');
        Observer.Expect('02/04/27 noon|row', '0DT');
        Observer.Verify();
    end;

    // ---- helpers: one fresh page per attempt; a refused text is observed instead of ending the test ----

    [Test]
    procedure DateTimeControl_SetValueOfVariantHoldingText_Refused()
    begin
        Initialize();
        TryVariant('02/04/27 05:06 PM');
        TryVariant('02/04/2027 05:06 PM');
        TryVariant('2/4/2027 5:06 PM');
        TryVariant('02/04/27 17:06');
        TryVariant('02/04/27');
        TryVariant('2027-02-04');
        TryVariant('2027-02-04 17:06');
        TryVariant('t');
        TryVariant('');
        TryVariant('2027-02-04T17:06:00Z');
#if BC28PLUS // BC 27 raises the .NET conversion error, BC 28 the Evaluate error
        Observer.Expect('02/04/27 05:06 PM|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('02/04/27 05:06 PM|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/27 05:06 PM|value', '');
        Observer.Expect('02/04/2027 05:06 PM|text', 'The value "02/04/2027 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('02/04/2027 05:06 PM|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/2027 05:06 PM|value', '');
        Observer.Expect('2/4/2027 5:06 PM|text', 'The value "2/4/2027 5:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('2/4/2027 5:06 PM|code', 'Evaluate:Conversion');
        Observer.Expect('2/4/2027 5:06 PM|value', '');
        Observer.Expect('02/04/27 17:06|text', 'The value "02/04/27 17:06" can''t be evaluated into type DateTime.');
        Observer.Expect('02/04/27 17:06|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/27 17:06|value', '');
        Observer.Expect('02/04/27|text', 'The value "02/04/27" can''t be evaluated into type DateTime.');
        Observer.Expect('02/04/27|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/27|value', '');
        Observer.Expect('2027-02-04|text', 'The value "2027-02-04" can''t be evaluated into type DateTime.');
        Observer.Expect('2027-02-04|code', 'Evaluate:Conversion');
        Observer.Expect('2027-02-04|value', '');
        Observer.Expect('2027-02-04 17:06|text', 'The value "2027-02-04 17:06" can''t be evaluated into type DateTime.');
        Observer.Expect('2027-02-04 17:06|code', 'Evaluate:Conversion');
        Observer.Expect('2027-02-04 17:06|value', '');
        Observer.Expect('t|text', 'The value "t" can''t be evaluated into type DateTime.');
        Observer.Expect('t|code', 'Evaluate:Conversion');
        Observer.Expect('t|value', '');
        Observer.Expect('|text', 'The value "" can''t be evaluated into type DateTime.');
        Observer.Expect('|code', 'Evaluate:Conversion');
        Observer.Expect('|value', '');
        Observer.Expect('2027-02-04T17:06:00Z|text', 'The value "2027-02-04T17:06:00Z" can''t be evaluated into type DateTime.');
        Observer.Expect('2027-02-04T17:06:00Z|code', 'Evaluate:Conversion');
        Observer.Expect('2027-02-04T17:06:00Z|value', '');
#else
        Observer.Expect('02/04/27 05:06 PM|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('02/04/27 05:06 PM|code', 'Conversion');
        Observer.Expect('02/04/27 05:06 PM|value', '');
        Observer.Expect('02/04/2027 05:06 PM|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('02/04/2027 05:06 PM|code', 'Conversion');
        Observer.Expect('02/04/2027 05:06 PM|value', '');
        Observer.Expect('2/4/2027 5:06 PM|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('2/4/2027 5:06 PM|code', 'Conversion');
        Observer.Expect('2/4/2027 5:06 PM|value', '');
        Observer.Expect('02/04/27 17:06|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('02/04/27 17:06|code', 'Conversion');
        Observer.Expect('02/04/27 17:06|value', '');
        Observer.Expect('02/04/27|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('02/04/27|code', 'Conversion');
        Observer.Expect('02/04/27|value', '');
        Observer.Expect('2027-02-04|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('2027-02-04|code', 'Conversion');
        Observer.Expect('2027-02-04|value', '');
        Observer.Expect('2027-02-04 17:06|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('2027-02-04 17:06|code', 'Conversion');
        Observer.Expect('2027-02-04 17:06|value', '');
        Observer.Expect('t|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('t|code', 'Conversion');
        Observer.Expect('t|value', '');
        Observer.Expect('|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('|code', 'Conversion');
        Observer.Expect('|value', '');
        Observer.Expect('2027-02-04T17:06:00Z|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('2027-02-04T17:06:00Z|code', 'Conversion');
        Observer.Expect('2027-02-04T17:06:00Z|value', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetValueOfVariantHoldingText_Refused()
    var
        Card: TestPage "TP DateTime Text Card";
        List: TestPage "TP DateTime Text List";
        Dialog: TestPage "TP DateTime Text Dialog";
        Typed: Variant;
        TypedCode: Code[20];
    begin
        Initialize();
        Typed := '02/04/27 05:06 PM';
        Card.OpenEdit();
        Card.First();
        asserterror Card.DtCtl.SetValue(Typed);
        Observer.ObserveError('card');
        Observer.Observe('card|value', Card.DtCtl.Value());
        Card.Close();
        List.OpenEdit();
        List.First();
        asserterror List.DtCtl.SetValue(Typed);
        Observer.ObserveError('list');
        List.Close();
        Dialog.OpenEdit();
        asserterror Dialog.DtVarCtl.SetValue(Typed);
        Observer.ObserveError('dialog');
        Typed := '02/04/31';
        asserterror Dialog.DateVarCtl.SetValue(Typed);
        Observer.ObserveError('dialog date');
        TypedCode := '02/04/27 05:06 PM';
        Typed := TypedCode;
        asserterror Dialog.DtVarCtl.SetValue(Typed);
        Observer.ObserveError('dialog code');
        Dialog.Close();
#if BC28PLUS // BC 27 raises the .NET conversion error, BC 28 the Evaluate error
        Observer.Expect('card|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('card|code', 'Evaluate:Conversion');
        Observer.Expect('card|value', '');
        Observer.Expect('list|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('list|code', 'Evaluate:Conversion');
        Observer.Expect('dialog|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('dialog|code', 'Evaluate:Conversion');
        Observer.Expect('dialog date|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dialog date|code', 'Evaluate:Conversion');
        Observer.Expect('dialog code|text', 'The value "02/04/27 05:06 PM" can''t be evaluated into type DateTime.');
        Observer.Expect('dialog code|code', 'Evaluate:Conversion');
#else
        Observer.Expect('card|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('card|code', 'Conversion');
        Observer.Expect('card|value', '');
        Observer.Expect('list|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('list|code', 'Conversion');
        Observer.Expect('dialog|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('dialog|code', 'Conversion');
        Observer.Expect('dialog date|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('dialog date|code', 'Conversion');
        Observer.Expect('dialog code|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime.');
        Observer.Expect('dialog code|code', 'Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DateField_SetValueOfVariantHoldingText_Refused()
    var
        Card: TestPage "TP DateTime Text Card";
        List: TestPage "TP DateTime Text List";
        Typed: Variant;
    begin
        Initialize();
        Typed := '02/04/31';
        Card.OpenEdit();
        Card.First();
        asserterror Card.DatCtl.SetValue(Typed);
        Observer.ObserveError('card');
        Observer.Observe('card|value', Card.DatCtl.Value());
        asserterror Card.ClosingCtl.SetValue(Typed);
        Observer.ObserveError('closing dates');
        Card.Close();
        List.OpenEdit();
        List.First();
        asserterror List.DatCtl.SetValue(Typed);
        Observer.ObserveError('list');
        List.Close();
#if BC28PLUS // BC 27 raises the .NET conversion error, BC 28 the Evaluate error
        Observer.Expect('card|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('card|code', 'Evaluate:Conversion');
        Observer.Expect('card|value', '');
        Observer.Expect('closing dates|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('closing dates|code', 'Evaluate:Conversion');
        Observer.Expect('list|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('list|code', 'Evaluate:Conversion');
#else
        Observer.Expect('card|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('card|code', 'Conversion');
        Observer.Expect('card|value', '');
        Observer.Expect('closing dates|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('closing dates|code', 'Conversion');
        Observer.Expect('list|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('list|code', 'Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DateControl_SetValueOfVariantHoldingText_Refused()
    begin
        Initialize();
        TryDateVariant('02/04/27');
        TryDateVariant('02/04/31');
        TryDateVariant('02/04/50');
        TryDateVariant('02/04/2027');
        TryDateVariant('2027-02-04');
#if BC28PLUS // BC 27 raises the .NET conversion error, BC 28 the Evaluate error
        Observer.Expect('02/04/27|text', 'The format of the Date ''02/04/27'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('02/04/27|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/27|value', '');
        Observer.Expect('02/04/31|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('02/04/31|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/31|value', '');
        Observer.Expect('02/04/50|text', 'The format of the Date ''02/04/50'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('02/04/50|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/50|value', '');
        Observer.Expect('02/04/2027|text', 'The format of the Date ''02/04/2027'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('02/04/2027|code', 'Evaluate:Conversion');
        Observer.Expect('02/04/2027|value', '');
        Observer.Expect('2027-02-04|text', 'The format of the Date ''2027-02-04'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('2027-02-04|code', 'Evaluate:Conversion');
        Observer.Expect('2027-02-04|value', '');
#else
        Observer.Expect('02/04/27|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('02/04/27|code', 'Conversion');
        Observer.Expect('02/04/27|value', '');
        Observer.Expect('02/04/31|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('02/04/31|code', 'Conversion');
        Observer.Expect('02/04/31|value', '');
        Observer.Expect('02/04/50|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('02/04/50|code', 'Conversion');
        Observer.Expect('02/04/50|value', '');
        Observer.Expect('02/04/2027|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('02/04/2027|code', 'Conversion');
        Observer.Expect('02/04/2027|value', '');
        Observer.Expect('2027-02-04|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime.');
        Observer.Expect('2027-02-04|code', 'Conversion');
        Observer.Expect('2027-02-04|value', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_MonthFirst()
    var
        Pg: TestPage "TP DateTime Text Card";
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        Pg.OpenEdit();
        Observer.Observe('27|set', Format(SetVar(Pg, '02/04/27 05:06 PM'), 0, 9));
        Observer.Observe('27', Pg.DtVarCtl.Value());
        Observer.Observe('31|set', Format(SetVar(Pg, '02/04/31 17:06'), 0, 9));
        Observer.Observe('31', Pg.DtVarCtl.Value());
        Observer.Observe('bad|set', Format(SetVar(Pg, '02/30/27 05:06 PM'), 0, 9));
        Observer.ObserveError('bad');
        Observer.Observe('date 31|set', Format(SetDate(Pg, '02/04/31'), 0, 9));
        Observer.Observe('date 31', Pg.DateVarCtl.Value());
        GlobalLanguage(Before);
        Observer.Expect('27|set', 'true');
        Observer.Expect('27', '2/4/2027 5:06 PM');
        Observer.Expect('31|set', 'true');
        Observer.Expect('31', '2/4/2031 5:06 PM');
        Observer.Expect('bad|set', 'false');
        Observer.Expect('bad|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. Der Wert „02/30/27 05:06 PM“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('bad|code', 'TestValidation');
        Observer.Expect('date 31|set', 'true');
        Observer.Expect('date 31', '2/4/2031');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_NumberAlone_IsDayOfThisMonth()
    begin
        Initialize();
        TryDayOfMonth('5', 5);
        TryDayOfMonth('05', 5);
        TryDayOfMonth('17', 17);
        Observer.Expect('5|ok', 'Yes');
        Observer.Expect('5|midnight of that day', 'Yes');
        Observer.Expect('05|ok', 'Yes');
        Observer.Expect('05|midnight of that day', 'Yes');
        Observer.Expect('17|ok', 'Yes');
        Observer.Expect('17|midnight of that day', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TimeWithoutDateOtherForms_Refused()
    begin
        Initialize();
        TryVar('5 PM');
        TryVar('5 P');
        TryVar('5:06 P');
        TryVar('5:06 A');
        TryVar('17:06');
        Observer.Expect('5 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''5 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('5 PM|code', 'TestValidation');
        Observer.Expect('5 PM|value', '');
        Observer.Expect('5 PM|stored', '');
        Observer.Expect('5 P|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''5 P'' is not an acceptable value for ''DtVarCtl''. The value "5 P" can''t be evaluated into type DateTime.''');
        Observer.Expect('5 P|code', 'TestValidation');
        Observer.Expect('5 P|value', '');
        Observer.Expect('5 P|stored', '');
        Observer.Expect('5:06 P|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''5:06 P'' is not an acceptable value for ''DtVarCtl''. The value "5:06 P" can''t be evaluated into type DateTime.''');
        Observer.Expect('5:06 P|code', 'TestValidation');
        Observer.Expect('5:06 P|value', '');
        Observer.Expect('5:06 P|stored', '');
        Observer.Expect('5:06 A|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''5:06 A'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('5:06 A|code', 'TestValidation');
        Observer.Expect('5:06 A|value', '');
        Observer.Expect('5:06 A|stored', '');
        Observer.Expect('17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''17:06'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('17:06|code', 'TestValidation');
        Observer.Expect('17:06|value', '');
        Observer.Expect('17:06|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_NoYearOtherSeparators_IsThisYear()
    begin
        Initialize();
        TryRelative('02/04');
        TryRelative('02-04');
        TryRelative('02.04');
        TryRelative('02-04 05:06 PM');
        TryRelative('02.04 05:06 PM');
        TryRelative('02/30');
        TryRelative('02-30 05:06 PM');
        Observer.Expect('02/04|ok', 'Yes');
        Observer.Expect('02/04|stored', '<this year>-02-04 00:00:00');
        Observer.Expect('02-04|ok', 'Yes');
        Observer.Expect('02-04|stored', '<this year>-02-04 00:00:00');
        Observer.Expect('02.04|ok', 'Yes');
        Observer.Expect('02.04|stored', '<this year>-02-04 00:00:00');
        Observer.Expect('02-04 05:06 PM|ok', 'Yes');
        Observer.Expect('02-04 05:06 PM|stored', '<this year>-02-04 17:06:00');
        Observer.Expect('02.04 05:06 PM|ok', 'Yes');
        Observer.Expect('02.04 05:06 PM|stored', '<this year>-02-04 17:06:00');
        Observer.Expect('02/30|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30'' is not an acceptable value for ''DtVarCtl''. The value "02/30" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30|code', 'TestValidation');
        Observer.Expect('02/30|stored', '');
        Observer.Expect('02-30 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02-30 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02-30 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02-30 05:06 PM|code', 'TestValidation');
        Observer.Expect('02-30 05:06 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_LongGroupOtherSeparators_ReadInPairs()
    begin
        Initialize();
        TryRelative('002-04-27');
        TryRelative('002.04.27');
        TryRelative('02-004-27');
        TryRelative('02-004-27 05:06 PM');
        TryRelative('002-04-27 05:06 PM');
        TryRelative('002.04.2027 05:06 PM');
        TryRelative('02-04-27 5:006 PM');
        TryRelative('002-04');
        TryRelative('02-04-1202700');
        Observer.Expect('002-04-27|ok', 'Yes');
        Observer.Expect('002-04-27|stored', '0002-04-27 00:00:00');
        Observer.Expect('002.04.27|ok', 'Yes');
        Observer.Expect('002.04.27|stored', '0002-04-27 00:00:00');
        Observer.Expect('02-004-27|ok', 'Yes');
        Observer.Expect('02-004-27|stored', '0004-02-27 00:00:00');
        Observer.Expect('02-004-27 05:06 PM|ok', 'Yes');
        Observer.Expect('02-004-27 05:06 PM|stored', '0004-02-27 17:06:00');
        Observer.Expect('002-04-27 05:06 PM|ok', 'Yes');
        Observer.Expect('002-04-27 05:06 PM|stored', '0002-04-27 17:06:00');
        Observer.Expect('002.04.2027 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''002.04.2...05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "002.04.2027 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('002.04.2027 05:06 PM|code', 'TestValidation');
        Observer.Expect('002.04.2027 05:06 PM|stored', '');
        Observer.Expect('02-04-27 5:006 PM|ok', 'Yes');
        Observer.Expect('02-04-27 5:006 PM|stored', '2027-02-04 17:00:06');
        Observer.Expect('002-04|ok', 'Yes');
        Observer.Expect('002-04|stored', '0002-04-01 00:00:00');
        Observer.Expect('02-04-1202700|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02-04-1202700'' is not an acceptable value for ''DtVarCtl''. The value "02-04-1202700" can''t be evaluated into type DateTime.''');
        Observer.Expect('02-04-1202700|code', 'TestValidation');
        Observer.Expect('02-04-1202700|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_OneOrThreeDigitYearOtherSeparators_AsWithSlash()
    begin
        Initialize();
        TryRelative('2-4-7');
        TryRelative('2.4.7');
        TryRelative('2-4-7 5:06 PM');
        TryRelative('2.4.027 5:06 PM');
        TryRelative('2-4-027');
        TryRelative('02.04.7 17:06');
        TryRelative('2-4-02027 5:06 PM');
        Observer.Expect('2-4-7|ok', 'Yes');
        Observer.Expect('2-4-7|stored', '2007-02-04 00:00:00');
        Observer.Expect('2.4.7|ok', 'Yes');
        Observer.Expect('2.4.7|stored', '2007-02-04 00:00:00');
        Observer.Expect('2-4-7 5:06 PM|ok', 'Yes');
        Observer.Expect('2-4-7 5:06 PM|stored', '2007-02-04 17:06:00');
        Observer.Expect('2.4.027 5:06 PM|ok', 'Yes');
        Observer.Expect('2.4.027 5:06 PM|stored', '0027-02-04 17:06:00');
        Observer.Expect('2-4-027|ok', 'Yes');
        Observer.Expect('2-4-027|stored', '0027-02-04 00:00:00');
        Observer.Expect('02.04.7 17:06|ok', 'Yes');
        Observer.Expect('02.04.7 17:06|stored', '2007-02-04 17:06:00');
        Observer.Expect('2-4-02027 5:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2-4-02027 5:06 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('2-4-02027 5:06 PM|code', 'TestValidation');
        Observer.Expect('2-4-02027 5:06 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_HourAloneOrLetterOtherDates_PerText()
    begin
        Initialize();
        TryRelative('02-04-27 5');
        TryRelative('02.04.27 5 PM');
        TryRelative('2027-02-04 5 PM');
        TryRelative('2027-02-04 5:06 P');
        TryRelative('02/04/27 5P');
        TryRelative('02/04/27 5:06 A');
        TryRelative('02/04/27 17');
        TryRelative('02/04/27 13 PM');
        TryRelative('02/30/27 5 PM');
        TryRelative('02/30/27 5:06 P');
        TryRelative('t 5');
        TryRelative('t 5 PM');
        TryRelative('t 5:06 P');
        TryRelative('020427');
        TryRelative('020427 5 PM');
        TryRelative('020427 1706');
        TryRelative('023027');
        Observer.Expect('02-04-27 5|ok', 'Yes');
        Observer.Expect('02-04-27 5|stored', '2027-02-04 05:00:00');
        Observer.Expect('02.04.27 5 PM|ok', 'Yes');
        Observer.Expect('02.04.27 5 PM|stored', '2027-02-04 17:00:00');
        Observer.Expect('2027-02-04 5 PM|ok', 'Yes');
        Observer.Expect('2027-02-04 5 PM|stored', '2027-02-04 17:00:00');
        Observer.Expect('2027-02-04 5:06 P|ok', 'Yes');
        Observer.Expect('2027-02-04 5:06 P|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27 5P|ok', 'Yes');
        Observer.Expect('02/04/27 5P|stored', '2027-02-04 17:00:00');
        Observer.Expect('02/04/27 5:06 A|ok', 'Yes');
        Observer.Expect('02/04/27 5:06 A|stored', '2027-02-04 05:06:00');
        Observer.Expect('02/04/27 17|ok', 'Yes');
        Observer.Expect('02/04/27 17|stored', '2027-02-04 17:00:00');
        Observer.Expect('02/04/27 13 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 13 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('02/04/27 13 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 13 PM|stored', '');
        Observer.Expect('02/30/27 5 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 5 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 5 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 5 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 5 PM|stored', '');
        Observer.Expect('02/30/27 5:06 P|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 5:06 P'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 5:06 P" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 5:06 P|code', 'TestValidation');
        Observer.Expect('02/30/27 5:06 P|stored', '');
        Observer.Expect('t 5|ok', 'Yes');
        Observer.Expect('t 5|stored', '<today> 05:00:00');
        Observer.Expect('t 5 PM|ok', 'Yes');
        Observer.Expect('t 5 PM|stored', '<today> 17:00:00');
        Observer.Expect('t 5:06 P|ok', 'Yes');
        Observer.Expect('t 5:06 P|stored', '<today> 17:06:00');
        Observer.Expect('020427|ok', 'Yes');
        Observer.Expect('020427|stored', '2027-02-04 00:00:00');
        Observer.Expect('020427 5 PM|ok', 'Yes');
        Observer.Expect('020427 5 PM|stored', '2027-02-04 17:00:00');
        Observer.Expect('020427 1706|ok', 'Yes');
        Observer.Expect('020427 1706|stored', '2027-02-04 17:06:00');
        Observer.Expect('023027|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''023027'' is not an acceptable value for ''DtVarCtl''. The value "023027" can''t be evaluated into type DateTime.''');
        Observer.Expect('023027|code', 'TestValidation');
        Observer.Expect('023027|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TimeAfterTOtherDates_DroppedExceptIso()
    begin
        Initialize();
        TryRelative('02-04-27T17:06');
        TryRelative('2027-02-04T17:06');
        TryRelative('02/04/2027T17:06');
        TryRelative('02/30/27T17:06');
        TryRelative('02/04/27T');
        TryRelative('02/04T17:06');
        Observer.Expect('02-04-27T17:06|ok', 'Yes');
        Observer.Expect('02-04-27T17:06|stored', '2027-02-04 00:00:00');
        Observer.Expect('2027-02-04T17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-02-04T17:06'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('2027-02-04T17:06|code', 'TestValidation');
        Observer.Expect('2027-02-04T17:06|stored', '');
        Observer.Expect('02/04/2027T17:06|ok', 'Yes');
        Observer.Expect('02/04/2027T17:06|stored', '2027-02-04 00:00:00');
        Observer.Expect('02/30/27T17:06|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27T17:06'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27T17:06" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27T17:06|code', 'TestValidation');
        Observer.Expect('02/30/27T17:06|stored', '');
        Observer.Expect('02/04/27T|ok', 'Yes');
        Observer.Expect('02/04/27T|stored', '2027-02-04 00:00:00');
        Observer.Expect('02/04T17:06|ok', 'Yes');
        Observer.Expect('02/04T17:06|stored', '2017-02-04 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_OtherMixedSeparators_PerText()
    begin
        Initialize();
        TryRelative('02-04/27 05:06 PM');
        TryRelative('02.04/27');
        TryRelative('02/04.2027 17:06');
        TryRelative('2027-02/04');
        TryRelative('02/30-27 05:06 PM');
        Observer.Expect('02-04/27 05:06 PM|ok', 'Yes');
        Observer.Expect('02-04/27 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('02.04/27|ok', 'Yes');
        Observer.Expect('02.04/27|stored', '2027-02-04 00:00:00');
        Observer.Expect('02/04.2027 17:06|ok', 'Yes');
        Observer.Expect('02/04.2027 17:06|stored', '2027-02-04 17:06:00');
        Observer.Expect('2027-02/04|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-02/04'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('2027-02/04|code', 'TestValidation');
        Observer.Expect('2027-02/04|stored', '');
        Observer.Expect('02/30-27 05:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30-27 05:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30-27 05:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30-27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/30-27 05:06 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TwoFaultsDayAndPmHour13_NotEvaluated()
    begin
        Initialize();
        TryVar('02/30/27 13:00 PM');
        TryVar('02/30/2027 13:00 PM');
        TryVar('02-30-27 13:00 PM');
        TryVar('02/29/27 23:00 PM');
        TryVar('13/04/27 23:00 PM');
        Observer.Expect('02/30/27 13:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 13:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 13:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 13:00 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 13:00 PM|value', '');
        Observer.Expect('02/30/27 13:00 PM|stored', '');
        Observer.Expect('02/30/2027 13:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/2027 13:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/2027 13:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/2027 13:00 PM|code', 'TestValidation');
        Observer.Expect('02/30/2027 13:00 PM|value', '');
        Observer.Expect('02/30/2027 13:00 PM|stored', '');
        Observer.Expect('02-30-27 13:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02-30-27 13:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "02-30-27 13:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02-30-27 13:00 PM|code', 'TestValidation');
        Observer.Expect('02-30-27 13:00 PM|value', '');
        Observer.Expect('02-30-27 13:00 PM|stored', '');
        Observer.Expect('02/29/27 23:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/29/27 23:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/29/27 23:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/29/27 23:00 PM|code', 'TestValidation');
        Observer.Expect('02/29/27 23:00 PM|value', '');
        Observer.Expect('02/29/27 23:00 PM|stored', '');
        Observer.Expect('13/04/27 23:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''13/04/27 23:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "13/04/27 23:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('13/04/27 23:00 PM|code', 'TestValidation');
        Observer.Expect('13/04/27 23:00 PM|value', '');
        Observer.Expect('13/04/27 23:00 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_TwoFaultsYearOrTime_NotEvaluated()
    begin
        Initialize();
        TryVar('02/04/00000 13:00 PM');
        TryVar('02/04/12027 13:00 PM');
        TryVar('2027-02-30 13:00 PM');
        TryVar('02/30/27 25:00');
        TryVar('02/30/27 13:00 AM');
        Observer.Expect('02/04/00000 13:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/00...13:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/00000 13:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/00000 13:00 PM|code', 'TestValidation');
        Observer.Expect('02/04/00000 13:00 PM|value', '');
        Observer.Expect('02/04/00000 13:00 PM|stored', '');
        Observer.Expect('02/04/12027 13:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/12...13:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/12027 13:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/12027 13:00 PM|code', 'TestValidation');
        Observer.Expect('02/04/12027 13:00 PM|value', '');
        Observer.Expect('02/04/12027 13:00 PM|stored', '');
        Observer.Expect('2027-02-30 13:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2027-02-30 13:00 PM'' is not an acceptable value for ''DtVarCtl''. The value "2027-02-30 13:00 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('2027-02-30 13:00 PM|code', 'TestValidation');
        Observer.Expect('2027-02-30 13:00 PM|value', '');
        Observer.Expect('2027-02-30 13:00 PM|stored', '');
        Observer.Expect('02/30/27 25:00|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 25:00'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 25:00" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 25:00|code', 'TestValidation');
        Observer.Expect('02/30/27 25:00|value', '');
        Observer.Expect('02/30/27 25:00|stored', '');
        Observer.Expect('02/30/27 13:00 AM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 13:00 AM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 13:00 AM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 13:00 AM|code', 'TestValidation');
        Observer.Expect('02/30/27 13:00 AM|value', '');
        Observer.Expect('02/30/27 13:00 AM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_PmHour13AndMinuteOrSecond60_Refused()
    begin
        Initialize();
        TryVar('02/04/27 13:60 PM');
        TryVar('02/04/27 13:00:60 PM');
        TryVar('02/30/27 13:60 PM');
        Observer.Expect('02/04/27 13:60 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27 13:60 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 13:60 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 13:60 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 13:60 PM|value', '');
        Observer.Expect('02/04/27 13:60 PM|stored', '');
        Observer.Expect('02/04/27 13:00:60 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27...00:60 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/04/27 13:00:60 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/04/27 13:00:60 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 13:00:60 PM|value', '');
        Observer.Expect('02/04/27 13:00:60 PM|stored', '');
        Observer.Expect('02/30/27 13:60 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/30/27 13:60 PM'' is not an acceptable value for ''DtVarCtl''. The value "02/30/27 13:60 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('02/30/27 13:60 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 13:60 PM|value', '');
        Observer.Expect('02/30/27 13:60 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_PmHour13LongEntry_NamedShortened()
    begin
        Initialize();
        TryVar('02/04/2027 13:00:00 PM');
        TryVar('02/04/27  13:00:00.123 PM');
        TryVar('02/04/2027 13:06:07.5 PM');
        Observer.Expect('02/04/2027 13:00:00 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/20...00:00 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('02/04/2027 13:00:00 PM|code', 'TestValidation');
        Observer.Expect('02/04/2027 13:00:00 PM|value', '');
        Observer.Expect('02/04/2027 13:00:00 PM|stored', '');
        Observer.Expect('02/04/27  13:00:00.123 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/27...0.123 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('02/04/27  13:00:00.123 PM|code', 'TestValidation');
        Observer.Expect('02/04/27  13:00:00.123 PM|value', '');
        Observer.Expect('02/04/27  13:00:00.123 PM|stored', '');
        Observer.Expect('02/04/2027 13:06:07.5 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''02/04/20...:07.5 PM'' is not an acceptable value for ''DtVarCtl''. The date is not valid.''');
        Observer.Expect('02/04/2027 13:06:07.5 PM|code', 'TestValidation');
        Observer.Expect('02/04/2027 13:06:07.5 PM|value', '');
        Observer.Expect('02/04/2027 13:06:07.5 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValue_BlanksBeforeTimeOrPm_PerText()
    begin
        Initialize();
        TryVar('2/4/27   5:06 PM');
        TryVar('2/4/2027   5:06 PM');
        TryVar('2/30/27   5:06 PM');
        TryVar('2/4/27 5:06   PM');
        TryVar('2/4/27    17:06');
        Observer.Expect('2/4/27   5:06 PM|ok', 'Yes');
        Observer.Expect('2/4/27   5:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27   5:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('2/4/2027   5:06 PM|ok', 'Yes');
        Observer.Expect('2/4/2027   5:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/2027   5:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('2/30/27   5:06 PM|text', 'Validation error for Field: DtVarCtl,  Message = ''Your entry of ''2/30/27   5:06 PM'' is not an acceptable value for ''DtVarCtl''. The value "2/30/27   5:06 PM" can''t be evaluated into type DateTime.''');
        Observer.Expect('2/30/27   5:06 PM|code', 'TestValidation');
        Observer.Expect('2/30/27   5:06 PM|value', '');
        Observer.Expect('2/30/27   5:06 PM|stored', '');
        Observer.Expect('2/4/27 5:06   PM|ok', 'Yes');
        Observer.Expect('2/4/27 5:06   PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27 5:06   PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('2/4/27    17:06|ok', 'Yes');
        Observer.Expect('2/4/27    17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/27    17:06|stored', '2027-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_DateWords_Refused()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        TryRelative('t');
        TryRelative('T');
        TryRelative('today');
        TryRelative('w');
        TryRelative('workdate');
        TryRelative('t 17:06');
        TryRelative('w 05:06 PM');
        GlobalLanguage(Before);
        Observer.Expect('t|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''t'' is not an acceptable value for ''DtVarCtl''. Der Wert „t“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('t|code', 'TestValidation');
        Observer.Expect('t|stored', '');
        Observer.Expect('T|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''T'' is not an acceptable value for ''DtVarCtl''. Der Wert „T“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('T|code', 'TestValidation');
        Observer.Expect('T|stored', '');
        Observer.Expect('today|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''today'' is not an acceptable value for ''DtVarCtl''. Der Wert „today“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('today|code', 'TestValidation');
        Observer.Expect('today|stored', '');
        Observer.Expect('w|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''w'' is not an acceptable value for ''DtVarCtl''. Der Wert „w“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('w|code', 'TestValidation');
        Observer.Expect('w|stored', '');
        Observer.Expect('workdate|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''workdate'' is not an acceptable value for ''DtVarCtl''. Der Wert „workdate“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('workdate|code', 'TestValidation');
        Observer.Expect('workdate|stored', '');
        Observer.Expect('t 17:06|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''t 17:06'' is not an acceptable value for ''DtVarCtl''. Der Wert „t 17:06“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('t 17:06|code', 'TestValidation');
        Observer.Expect('t 17:06|stored', '');
        Observer.Expect('w 05:06 PM|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''w 05:06 PM'' is not an acceptable value for ''DtVarCtl''. Der Wert „w 05:06 PM“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('w 05:06 PM|code', 'TestValidation');
        Observer.Expect('w 05:06 PM|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_GermanWords_PerText()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        TryRelative('heute');
        TryRelative('a');
        TryRelative('arbeitsdatum');
        TryRelative('h');
        GlobalLanguage(Before);
        Observer.Expect('heute|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''heute'' is not an acceptable value for ''DtVarCtl''. Der Wert „heute“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('heute|code', 'TestValidation');
        Observer.Expect('heute|stored', '');
        Observer.Expect('a|ok', 'Yes');
        Observer.Expect('a|stored', '<workdate> 00:00:00');
        Observer.Expect('arbeitsdatum|ok', 'Yes');
        Observer.Expect('arbeitsdatum|stored', '<workdate> 00:00:00');
        Observer.Expect('h|ok', 'Yes');
        Observer.Expect('h|stored', '<today> 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_DateForms_AsUnder1033()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        TryVar('02/04/27');
        TryVar('02/04/2027');
        TryVar('02.04.2027');
        TryVar('02.04.27');
        TryVar('02.04.27 05:06 PM');
        TryVar('02-04-27');
        TryVar('02-04-2027 17:06');
        TryVar('2027-02-04');
        TryVar('2027-02-04 17:06');
        TryVar('30.12.2027');
        TryVar('30.12.2027 17:06');
        TryVar('30/12/27 17:06');
        GlobalLanguage(Before);
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027 12:00 AM');
        Observer.Expect('02/04/27|stored', '2027-02-04 00:00:00');
        Observer.Expect('02/04/2027|ok', 'Yes');
        Observer.Expect('02/04/2027|value', '2/4/2027 12:00 AM');
        Observer.Expect('02/04/2027|stored', '2027-02-04 00:00:00');
        Observer.Expect('02.04.2027|ok', 'Yes');
        Observer.Expect('02.04.2027|value', '2/4/2027 12:00 AM');
        Observer.Expect('02.04.2027|stored', '2027-02-04 00:00:00');
        Observer.Expect('02.04.27|ok', 'Yes');
        Observer.Expect('02.04.27|value', '2/4/2027 12:00 AM');
        Observer.Expect('02.04.27|stored', '2027-02-04 00:00:00');
        Observer.Expect('02.04.27 05:06 PM|ok', 'Yes');
        Observer.Expect('02.04.27 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02.04.27 05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('02-04-27|ok', 'Yes');
        Observer.Expect('02-04-27|value', '2/4/2027 12:00 AM');
        Observer.Expect('02-04-27|stored', '2027-02-04 00:00:00');
        Observer.Expect('02-04-2027 17:06|ok', 'Yes');
        Observer.Expect('02-04-2027 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('02-04-2027 17:06|stored', '2027-02-04 17:06:00');
        Observer.Expect('2027-02-04|ok', 'Yes');
        Observer.Expect('2027-02-04|value', '2/4/2027 12:00 AM');
        Observer.Expect('2027-02-04|stored', '2027-02-04 00:00:00');
        Observer.Expect('2027-02-04 17:06|ok', 'Yes');
        Observer.Expect('2027-02-04 17:06|value', '2/4/2027 5:06 PM');
        Observer.Expect('2027-02-04 17:06|stored', '2027-02-04 17:06:00');
        Observer.Expect('30.12.2027|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''30.12.2027'' is not an acceptable value for ''DtVarCtl''. Der Wert „30.12.2027“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('30.12.2027|code', 'TestValidation');
        Observer.Expect('30.12.2027|value', '');
        Observer.Expect('30.12.2027|stored', '');
        Observer.Expect('30.12.2027 17:06|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''30.12.2027 17:06'' is not an acceptable value for ''DtVarCtl''. Der Wert „30.12.2027 17:06“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('30.12.2027 17:06|code', 'TestValidation');
        Observer.Expect('30.12.2027 17:06|value', '');
        Observer.Expect('30.12.2027 17:06|stored', '');
        Observer.Expect('30/12/27 17:06|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''30/12/27 17:06'' is not an acceptable value for ''DtVarCtl''. Der Wert „30/12/27 17:06“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('30/12/27 17:06|code', 'TestValidation');
        Observer.Expect('30/12/27 17:06|value', '');
        Observer.Expect('30/12/27 17:06|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_Years_AsUnder1033()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        TryVar('02/04/7 05:06 PM');
        TryVar('2-4-7 5:06 PM');
        TryVar('02/04/027 05:06 PM');
        TryVar('02/04/0027 05:06 PM');
        TryVar('02/04/00 05:06 PM');
        TryVar('02/04/49 05:06 PM');
        TryVar('02/04/50 05:06 PM');
        GlobalLanguage(Before);
        Observer.Expect('02/04/7 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/7 05:06 PM|value', '2/4/2007 5:06 PM');
        Observer.Expect('02/04/7 05:06 PM|stored', '2007-02-04 17:06:00');
        Observer.Expect('2-4-7 5:06 PM|ok', 'Yes');
        Observer.Expect('2-4-7 5:06 PM|value', '2/4/2007 5:06 PM');
        Observer.Expect('2-4-7 5:06 PM|stored', '2007-02-04 17:06:00');
        Observer.Expect('02/04/027 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/027 05:06 PM|value', '2/4/0027 5:06 PM');
        Observer.Expect('02/04/027 05:06 PM|stored', '0027-02-04 17:06:00');
        Observer.Expect('02/04/0027 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/0027 05:06 PM|value', '2/4/0027 5:06 PM');
        Observer.Expect('02/04/0027 05:06 PM|stored', '0027-02-04 17:06:00');
        Observer.Expect('02/04/00 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/00 05:06 PM|value', '2/4/2000 5:06 PM');
        Observer.Expect('02/04/00 05:06 PM|stored', '2000-02-04 17:06:00');
        Observer.Expect('02/04/49 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/49 05:06 PM|value', '2/4/2049 5:06 PM');
        Observer.Expect('02/04/49 05:06 PM|stored', '2049-02-04 17:06:00');
        Observer.Expect('02/04/50 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/50 05:06 PM|value', '2/4/1950 5:06 PM');
        Observer.Expect('02/04/50 05:06 PM|stored', '1950-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_TimeForms_AsUnder1033()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        TryVar('02/04/27 1706');
        TryVar('02/04/27 17:06:07');
        TryVar('02/04/27 17:06:07.123');
        TryVar('02/04/27 05:06:07 PM');
        TryVar('02/04/27 5:06pm');
        TryVar('02/04/27  05:06 PM');
        TryVar('02/04/27 0:30 AM');
        TryVar('02/29/28 05:06 PM');
        TryVar('1/1/0001 12:00 AM');
        TryVar('2/4/2027 5:06 PM');
        GlobalLanguage(Before);
        Observer.Expect('02/04/27 1706|ok', 'Yes');
        Observer.Expect('02/04/27 1706|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 1706|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27 17:06:07|ok', 'Yes');
        Observer.Expect('02/04/27 17:06:07|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 17:06:07|stored', '2027-02-04 17:06:07');
        Observer.Expect('02/04/27 17:06:07.123|ok', 'Yes');
        Observer.Expect('02/04/27 17:06:07.123|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 17:06:07.123|stored', '2027-02-04 17:06:07.123');
        Observer.Expect('02/04/27 05:06:07 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06:07 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 05:06:07 PM|stored', '2027-02-04 17:06:07');
        Observer.Expect('02/04/27 5:06pm|ok', 'Yes');
        Observer.Expect('02/04/27 5:06pm|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 5:06pm|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27  05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/27  05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27  05:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Expect('02/04/27 0:30 AM|ok', 'Yes');
        Observer.Expect('02/04/27 0:30 AM|value', '2/4/2027 12:30 AM');
        Observer.Expect('02/04/27 0:30 AM|stored', '2027-02-04 00:30:00');
        Observer.Expect('02/29/28 05:06 PM|ok', 'Yes');
        Observer.Expect('02/29/28 05:06 PM|value', '2/29/2028 5:06 PM');
        Observer.Expect('02/29/28 05:06 PM|stored', '2028-02-29 17:06:00');
        Observer.Expect('1/1/0001 12:00 AM|ok', 'Yes');
        Observer.Expect('1/1/0001 12:00 AM|value', '');
        Observer.Expect('1/1/0001 12:00 AM|stored', '0DT');
        Observer.Expect('2/4/2027 5:06 PM|ok', 'Yes');
        Observer.Expect('2/4/2027 5:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('2/4/2027 5:06 PM|stored', '2027-02-04 17:06:00');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_OtherTexts_RefusedInGerman()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        TryVar('02/04/27 13:00 PM');
        TryVar('02/30/2027 05:06:07 PM');
        TryVar('05:06 PM');
        TryVar('noon');
        TryVar('02/04/27 25:00');
        GlobalLanguage(Before);
        Observer.Expect('02/04/27 13:00 PM|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''02/04/27 13:00 PM'' is not an acceptable value for ''DtVarCtl''. Das Datum ist ungültig.');
        Observer.Expect('02/04/27 13:00 PM|code', 'TestValidation');
        Observer.Expect('02/04/27 13:00 PM|value', '');
        Observer.Expect('02/04/27 13:00 PM|stored', '');
        Observer.Expect('02/30/2027 05:06:07 PM|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''02/30/20...06:07 PM'' is not an acceptable value for ''DtVarCtl''. Der Wert „02/30/2027 05:06:07 PM“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('02/30/2027 05:06:07 PM|code', 'TestValidation');
        Observer.Expect('02/30/2027 05:06:07 PM|value', '');
        Observer.Expect('02/30/2027 05:06:07 PM|stored', '');
        Observer.Expect('05:06 PM|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''05:06 PM'' is not an acceptable value for ''DtVarCtl''. Das Datum ist ungültig.');
        Observer.Expect('05:06 PM|code', 'TestValidation');
        Observer.Expect('05:06 PM|value', '');
        Observer.Expect('05:06 PM|stored', '');
        Observer.Expect('noon|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''noon'' is not an acceptable value for ''DtVarCtl''. Der Wert „noon“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('noon|code', 'TestValidation');
        Observer.Expect('noon|value', '');
        Observer.Expect('noon|stored', '');
        Observer.Expect('02/04/27 25:00|text', 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: Your entry of ''02/04/27 25:00'' is not an acceptable value for ''DtVarCtl''. Der Wert „02/04/27 25:00“ kann nicht in Typ DateTime ausgewertet werden.');
        Observer.Expect('02/04/27 25:00|code', 'TestValidation');
        Observer.Expect('02/04/27 25:00|value', '');
        Observer.Expect('02/04/27 25:00|stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeField_SetValueUnderGlobalLanguage1031_AsVariable()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        TryField('02/04/27 05:06 PM');
        TryField('02.04.2027');
        TryField('02/30/27 05:06 PM');
        GlobalLanguage(Before);
        Observer.Expect('02/04/27 05:06 PM|ok', 'Yes');
        Observer.Expect('02/04/27 05:06 PM|value', '2/4/2027 5:06 PM');
        Observer.Expect('02/04/27 05:06 PM|row', '2027-02-04 17:06:00');
        Observer.Expect('02.04.2027|ok', 'Yes');
        Observer.Expect('02.04.2027|value', '2/4/2027 12:00 AM');
        Observer.Expect('02.04.2027|row', '2027-02-04 00:00:00');
        Observer.Expect('02/30/27 05:06 PM|text', 'Überprüfungsfehler für das Feld ''DtCtl''. Fehlermeldung: Your entry of ''02/30/27 05:06 PM'' is not an acceptable value for ''Dt''. Der Wert „02/30/27 05:06 PM“ kann nicht in Typ DateTime ausgewertet werden. (Wählen Sie ''Aktualisieren'' aus, um Fehler zu verwerfen.)');
        Observer.Expect('02/30/27 05:06 PM|code', 'TestValidation');
        Observer.Expect('02/30/27 05:06 PM|value', '');
        Observer.Expect('02/30/27 05:06 PM|row', '0DT');
        Observer.Verify();
    end;

    [Test]
    procedure DateControl_SetValueUnderGlobalLanguage1031_PerText()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        TryDate('02/04/27');
        TryDate('02/04/31');
        TryDate('02/04/49');
        TryDate('02/04/50');
        TryDate('02/04/2031');
        TryDate('2031-02-04');
        TryDate('02/30/31');
        GlobalLanguage(Before);
        Observer.Expect('02/04/27|ok', 'Yes');
        Observer.Expect('02/04/27|value', '2/4/2027');
        Observer.Expect('02/04/27|stored', '2027-02-04');
        Observer.Expect('02/04/31|ok', 'Yes');
        Observer.Expect('02/04/31|value', '2/4/2031');
        Observer.Expect('02/04/31|stored', '2031-02-04');
        Observer.Expect('02/04/49|ok', 'Yes');
        Observer.Expect('02/04/49|value', '2/4/2049');
        Observer.Expect('02/04/49|stored', '2049-02-04');
        Observer.Expect('02/04/50|ok', 'Yes');
        Observer.Expect('02/04/50|value', '2/4/1950');
        Observer.Expect('02/04/50|stored', '1950-02-04');
        Observer.Expect('02/04/2031|ok', 'Yes');
        Observer.Expect('02/04/2031|value', '2/4/2031');
        Observer.Expect('02/04/2031|stored', '2031-02-04');
        Observer.Expect('2031-02-04|ok', 'Yes');
        Observer.Expect('2031-02-04|value', '2/4/2031');
        Observer.Expect('2031-02-04|stored', '2031-02-04');
        Observer.Expect('02/30/31|text', 'Überprüfungsfehler für das Feld ''DateVarCtl''. Fehlermeldung: Your entry of ''02/30/31'' is not an acceptable value for ''DateVarCtl''. Das Format Date „02/30/31“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden.');
        Observer.Expect('02/30/31|code', 'TestValidation');
        Observer.Expect('02/30/31|value', '');
        Observer.Expect('02/30/31|stored', '');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "TP DateTime Text Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
    end;

    local procedure ObserveOutcome(Input: Text; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe(Input + '|ok', 'Yes')
        else
            Observer.ObserveError(Input);
    end;

    local procedure TryVar(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
    begin
        Pg.OpenEdit();
        ObserveOutcome(Input, SetVar(Pg, Input));
        Observer.Observe(Input + '|value', Pg.DtVarCtl.Value());
        Observer.Observe(Input + '|stored', Pg.StoredCtl.Value());
        Pg.Close();
    end;

    // The month depends on the day of the run: only the relation to it is observed.
    local procedure TryDayOfMonth(Input: Text; Day: Integer)
    var
        Pg: TestPage "TP DateTime Text Card";
        Expected: Date;
    begin
        Expected := DMY2Date(Day, Date2DMY(Today(), 2), Date2DMY(Today(), 3));
        Pg.OpenEdit();
        ObserveOutcome(Input, SetVar(Pg, Input));
        Observer.Observe(Input + '|midnight of that day', Format(Pg.StoredCtl.Value() = Format(Expected, 0, 9) + ' 00:00:00'));
        Pg.Close();
    end;

    local procedure TryRelative(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
        Stored: Text;
    begin
        Pg.OpenEdit();
        ObserveOutcome(Input, SetVar(Pg, Input));
        Stored := Pg.StoredCtl.Value();
        Stored := Stored.Replace(Format(Today(), 0, 9), '<today>').Replace(Format(WorkDate(), 0, 9), '<workdate>');
        Stored := Stored.Replace(Format(Date2DMY(Today(), 3)) + '-', '<this year>-');
        Observer.Observe(Input + '|stored', Stored);
        Pg.Close();
    end;

    local procedure TryDate(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
    begin
        Pg.OpenEdit();
        ObserveOutcome(Input, SetDate(Pg, Input));
        Observer.Observe(Input + '|value', Pg.DateVarCtl.Value());
        Observer.Observe(Input + '|stored', Pg.StoredCtl.Value());
        Pg.Close();
    end;

    local procedure TryField(Input: Text)
    var
        Row: Record "TP DateTime Text Row";
        Pg: TestPage "TP DateTime Text Card";
    begin
        Row.Get(1);
        Row.Dt := 0DT;
        Row.Modify();
        Commit();
        Pg.OpenEdit();
        Pg.GoToRecord(Row);
        ObserveOutcome(Input, SetField(Pg, Input));
        Observer.Observe(Input + '|value', Pg.DtCtl.Value());
        Pg.Close();
        ObserveRow(Input);
    end;

    local procedure ObserveRow(Input: Text)
    var
        Row: Record "TP DateTime Text Row";
    begin
        Row.Get(1);
        if Row.Dt = 0DT then
            Observer.Observe(Input + '|row', '0DT')
        else
            Observer.Observe(Input + '|row', Format(DT2Date(Row.Dt), 0, 9) + ' ' + Format(DT2Time(Row.Dt), 0, 9));
    end;

    [TryFunction]
    local procedure SetVar(var Pg: TestPage "TP DateTime Text Card"; Input: Text)
    begin
        Pg.DtVarCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure SetDate(var Pg: TestPage "TP DateTime Text Card"; Input: Text)
    begin
        Pg.DateVarCtl.SetValue(Input);
    end;

    [TryFunction]
    local procedure SetField(var Pg: TestPage "TP DateTime Text Card"; Input: Text)
    begin
        Pg.DtCtl.SetValue(Input);
    end;

    local procedure TryVariant(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
        Typed: Variant;
    begin
        Typed := Input;
        Pg.OpenEdit();
        ObserveOutcome(Input, SetVariant(Pg, Typed));
        Observer.Observe(Input + '|value', Pg.DtVarCtl.Value());
        Pg.Close();
    end;

    local procedure TryDateVariant(Input: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
        Typed: Variant;
    begin
        Typed := Input;
        Pg.OpenEdit();
        ObserveOutcome(Input, SetDateVariant(Pg, Typed));
        Observer.Observe(Input + '|value', Pg.DateVarCtl.Value());
        Pg.Close();
    end;

    [TryFunction]
    local procedure SetVariant(var Pg: TestPage "TP DateTime Text Card"; Typed: Variant)
    begin
        Pg.DtVarCtl.SetValue(Typed);
    end;

    [TryFunction]
    local procedure SetDateVariant(var Pg: TestPage "TP DateTime Text Card"; Typed: Variant)
    begin
        Pg.DateVarCtl.SetValue(Typed);
    end;
}
