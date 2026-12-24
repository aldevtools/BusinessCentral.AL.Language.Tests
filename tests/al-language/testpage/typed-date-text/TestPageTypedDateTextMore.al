// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); the table and the card of TestPageTypedDateText.al
// Area: more texts given to TestPage SetValue on a DateTime or a Date control, next to the forms of TestPageTypedDateText.al.
// Facts:
//   - Three or more digits for a month, day, hour or minute are grouped in another way (02/004/27 is 27 February of the year 4).
//   - An hour alone, four digits, six digits for the date and a date without a year (this year) are read; words that name no date and
//     a text after the time are refused. A time after T is dropped (02/04/27T17:06 is midnight).
//   - A Date control drops a time after the date.
// Not measured: another GlobalLanguage than 1033.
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
}
