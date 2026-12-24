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
//   - A Variant that holds a Text or a Code is not read as typed text: every text tried is refused with Evaluate:Conversion.
//   - Under GlobalLanguage 1031 the same texts are read, month first; the refusal is in German.
// Not measured: other GlobalLanguages; under 1031 only the texts of its test; a Variant on a page part or a request page.
// Probe: written against BC 28.5; the values were observed on BC and converted, never typed by hand.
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
        Observer.Expect('card|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('card|code', 'Evaluate:Conversion');
        Observer.Expect('card|value', '');
        Observer.Expect('closing dates|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('closing dates|code', 'Evaluate:Conversion');
        Observer.Expect('list|text', 'The format of the Date ''02/04/31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('list|code', 'Evaluate:Conversion');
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
