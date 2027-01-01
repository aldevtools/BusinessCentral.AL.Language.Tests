// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-calcdate-dateformula-date-method
// Scope: in-scope. CalcDate at both ends of the calendar, for the shapes CalcDateFormulaOverflow.al does not have: the weekday unit WD
//   from and near 9999-12-31; every unit before the first day, from 0001-01-02 and 0001-01-03; formulas that leave the calendar and come
//   back; results in range from the same two bases; later bases whose result is one of the first days.
// Fixtures used: Probe Observer (codeunit 69160); own object codeunit 82997 "CalcDate WD And First Days"
// Probe: from al-runner issue 8084 (CalcDate out of range), asked for in the review of CalcDateFormulaOverflow.al.
// Facts, as the cells here show them (measured by CI run 49157623591 on 27.5, 28.5 and 29.0, the same on all three; the DateFormula and
//   the text agree in every cell, and Evaluate accepts every formula here):
//   - In every cell where a part of the formula, applied in order, gives a date before 0001-01-02 or after 9999-12-31, CalcDate raises
//     'The date is not valid.' with code DateInvalid. In every other cell it returns the date. The error comes from CalcDate itself: the
//     base was assigned, and CalcDate did not return.
//   - That includes the result of an earlier part: <-1D+1D> and <-1M+1M> from 0001-01-02, and <1D-1D> and <1M-1M> from 9999-12-31,
//     raise. <-1D+1D> from 0001-01-03 gives 0001-01-03.
//   - A result on 0001-01-01 raises and is not the blank date: <-CM> from 0001-01-15, <-1M> from 0001-02-01, and <-CY> and <-WD1> from
//     0001-01-03. <-1M> from 0001-02-02 gives 0001-01-02.
//   - In these cells <WDn> gives the next such weekday strictly after the base, and <-WDn> the last one strictly before it: from Friday
//     9999-12-24, <WD5> gives 9999-12-31; from Friday 9999-12-31, <WD5> raises and <-WD5> gives 9999-12-24.
//   - <0D>, <1D>, <1M> and <CM> from 0001-01-02 and 0001-01-03 return the date in range.
// How to read an observation:
//   - '<formula> evaluate' is Evaluate of the formula text into a DateFormula: 'ok ' and the formula in format 9, or |text and |code.
//   - '<formula> <base> df' is CalcDate with that DateFormula, '<formula> <base> text' is CalcDate with the formula text. The value is
//     'ok ' and the result in format 9, followed by ' is 0D' when the result equals 0D. An error gives |text, |code and |reached:
//     'start', 'assigned' (the base is in a variable) or 'calculated' (CalcDate returned, so Format or the comparison raised).
//   - 'not run' for df: Evaluate refused the formula, so there is no DateFormula to pass.
// Weekdays: 9999-12-31 is a Friday (WD5), 0001-01-01 a Monday, 0001-01-02 a Tuesday.
// Every base is a fixed date made by DMY2Date inside the TryFunction, because the literals 00010101D and 00010102D are invalid by
//   themselves (CalcDateFormulaOverflow.al). Bracketed formulas, so the formula letters do not depend on the language.
// Not measured: closing dates as the base; the base 0D; CalcDate with one argument (today as the base); a formula that is not
//   bracketed; formulas with three or more parts; what <1WD> counts. From Wednesday 9999-12-15 it gives 9999-12-16 and from 9999-12-31
//   it raises, and one result in range does not show whether the unit counts days or working days. No other number in front of WD.
// BC versions: 27, 28, 29 by CI
codeunit 82997 "CalcDate WD And First Days"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        DF: DateFormula;
        FormulaText: Text;
        HasFormula: Boolean;
        Reached: Text;

    // Takes the formula for the From calls that follow, and records whether Evaluate accepts it.
    local procedure Formula(var Observer: Codeunit "Probe Observer"; NewFormulaText: Text)
    begin
        FormulaText := NewFormulaText;
        Clear(DF);
        ClearLastError();
        HasFormula := TryEvaluate();
        if HasFormula then
            Observer.Observe(FormulaText + ' evaluate', 'ok ' + Format(DF, 0, 9))
        else
            Observer.ObserveError(FormulaText + ' evaluate');
    end;

    // CalcDate with the current formula from the base Y-M-D, with the DateFormula and with the text.
    local procedure From(var Observer: Codeunit "Probe Observer"; Y: Integer; M: Integer; D: Integer)
    var
        Name: Text;
    begin
        Name := FormulaText + ' ' + Digits(Y, 4) + '-' + Digits(M, 2) + '-' + Digits(D, 2);
        if HasFormula then begin
            ClearLastError();
            Step(Observer, Name + ' df', TryCalcDateFormula(Y, M, D));
        end else
            Observer.Observe(Name + ' df', 'not run');
        ClearLastError();
        Step(Observer, Name + ' text', TryCalcDateText(Y, M, D));
    end;

    local procedure Step(var Observer: Codeunit "Probe Observer"; Name: Text; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe(Name, 'ok ' + Reached)
        else begin
            Observer.ObserveError(Name);
            Observer.Observe(Name + '|reached', Reached);
        end;
    end;

    local procedure Digits(Number: Integer; Width: Integer): Text
    var
        NumberText: Text;
    begin
        NumberText := Format(Number, 0, 9);
        exit(PadStr('', Width - StrLen(NumberText), '0') + NumberText);
    end;

    local procedure Describe(Result: Date): Text
    begin
        if Result = 0D then
            exit(Format(Result, 0, 9) + ' is 0D');
        exit(Format(Result, 0, 9));
    end;

    [TryFunction]
    local procedure TryEvaluate()
    begin
        Evaluate(DF, FormulaText);
    end;

    [TryFunction]
    local procedure TryCalcDateFormula(Y: Integer; M: Integer; D: Integer)
    var
        Base: Date;
        Result: Date;
    begin
        Reached := 'start';
        Base := DMY2Date(D, M, Y);
        Reached := 'assigned';
        Result := CalcDate(DF, Base);
        Reached := 'calculated';
        Reached := Describe(Result);
    end;

    [TryFunction]
    local procedure TryCalcDateText(Y: Integer; M: Integer; D: Integer)
    var
        Base: Date;
        Result: Date;
    begin
        Reached := 'start';
        Base := DMY2Date(D, M, Y);
        Reached := 'assigned';
        Result := CalcDate(FormulaText, Base);
        Reached := 'calculated';
        Reached := Describe(Result);
    end;

    // The current formula from 0001-01-02 and from 0001-01-03.
    local procedure FromFirstDays(var Observer: Codeunit "Probe Observer")
    begin
        From(Observer, 1, 1, 2);
        From(Observer, 1, 1, 3);
    end;

    [Test]
    procedure Weekday_FromLastDay()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<WD1>');
        From(Observer, 9999, 12, 31);
        Formula(Observer, '<WD5>');
        From(Observer, 9999, 12, 31);
        Formula(Observer, '<WD7>');
        From(Observer, 9999, 12, 31);
        Formula(Observer, '<-WD1>');
        From(Observer, 9999, 12, 31);
        Formula(Observer, '<-WD5>');
        From(Observer, 9999, 12, 31);
        Observer.Expect('<WD1> evaluate', 'ok WD1');
        Observer.Expect('<WD1> 9999-12-31 df|text', 'The date is not valid.');
        Observer.Expect('<WD1> 9999-12-31 df|code', 'DateInvalid');
        Observer.Expect('<WD1> 9999-12-31 df|reached', 'assigned');
        Observer.Expect('<WD1> 9999-12-31 text|text', 'The date is not valid.');
        Observer.Expect('<WD1> 9999-12-31 text|code', 'DateInvalid');
        Observer.Expect('<WD1> 9999-12-31 text|reached', 'assigned');
        Observer.Expect('<WD5> evaluate', 'ok WD5');
        Observer.Expect('<WD5> 9999-12-31 df|text', 'The date is not valid.');
        Observer.Expect('<WD5> 9999-12-31 df|code', 'DateInvalid');
        Observer.Expect('<WD5> 9999-12-31 df|reached', 'assigned');
        Observer.Expect('<WD5> 9999-12-31 text|text', 'The date is not valid.');
        Observer.Expect('<WD5> 9999-12-31 text|code', 'DateInvalid');
        Observer.Expect('<WD5> 9999-12-31 text|reached', 'assigned');
        Observer.Expect('<WD7> evaluate', 'ok WD7');
        Observer.Expect('<WD7> 9999-12-31 df|text', 'The date is not valid.');
        Observer.Expect('<WD7> 9999-12-31 df|code', 'DateInvalid');
        Observer.Expect('<WD7> 9999-12-31 df|reached', 'assigned');
        Observer.Expect('<WD7> 9999-12-31 text|text', 'The date is not valid.');
        Observer.Expect('<WD7> 9999-12-31 text|code', 'DateInvalid');
        Observer.Expect('<WD7> 9999-12-31 text|reached', 'assigned');
        Observer.Expect('<-WD1> evaluate', 'ok -WD1');
        Observer.Expect('<-WD1> 9999-12-31 df', 'ok 9999-12-27');
        Observer.Expect('<-WD1> 9999-12-31 text', 'ok 9999-12-27');
        Observer.Expect('<-WD5> evaluate', 'ok -WD5');
        Observer.Expect('<-WD5> 9999-12-31 df', 'ok 9999-12-24');
        Observer.Expect('<-WD5> 9999-12-31 text', 'ok 9999-12-24');
        Observer.Verify();
    end;

    [Test]
    procedure Weekday_NearLastDay()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<WD1>');
        From(Observer, 9999, 12, 15);
        Formula(Observer, '<WD5>');
        From(Observer, 9999, 12, 24);
        From(Observer, 9999, 12, 27);
        From(Observer, 9999, 12, 30);
        Formula(Observer, '<WD6>');
        From(Observer, 9999, 12, 30);
        Formula(Observer, '<WD7>');
        From(Observer, 9999, 12, 30);
        Observer.Expect('<WD1> evaluate', 'ok WD1');
        Observer.Expect('<WD1> 9999-12-15 df', 'ok 9999-12-20');
        Observer.Expect('<WD1> 9999-12-15 text', 'ok 9999-12-20');
        Observer.Expect('<WD5> evaluate', 'ok WD5');
        Observer.Expect('<WD5> 9999-12-24 df', 'ok 9999-12-31');
        Observer.Expect('<WD5> 9999-12-24 text', 'ok 9999-12-31');
        Observer.Expect('<WD5> 9999-12-27 df', 'ok 9999-12-31');
        Observer.Expect('<WD5> 9999-12-27 text', 'ok 9999-12-31');
        Observer.Expect('<WD5> 9999-12-30 df', 'ok 9999-12-31');
        Observer.Expect('<WD5> 9999-12-30 text', 'ok 9999-12-31');
        Observer.Expect('<WD6> evaluate', 'ok WD6');
        Observer.Expect('<WD6> 9999-12-30 df|text', 'The date is not valid.');
        Observer.Expect('<WD6> 9999-12-30 df|code', 'DateInvalid');
        Observer.Expect('<WD6> 9999-12-30 df|reached', 'assigned');
        Observer.Expect('<WD6> 9999-12-30 text|text', 'The date is not valid.');
        Observer.Expect('<WD6> 9999-12-30 text|code', 'DateInvalid');
        Observer.Expect('<WD6> 9999-12-30 text|reached', 'assigned');
        Observer.Expect('<WD7> evaluate', 'ok WD7');
        Observer.Expect('<WD7> 9999-12-30 df|text', 'The date is not valid.');
        Observer.Expect('<WD7> 9999-12-30 df|code', 'DateInvalid');
        Observer.Expect('<WD7> 9999-12-30 df|reached', 'assigned');
        Observer.Expect('<WD7> 9999-12-30 text|text', 'The date is not valid.');
        Observer.Expect('<WD7> 9999-12-30 text|code', 'DateInvalid');
        Observer.Expect('<WD7> 9999-12-30 text|reached', 'assigned');
        Observer.Verify();
    end;

    [Test]
    procedure Weekday_NumberInFront()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<1WD>');
        From(Observer, 9999, 12, 15);
        From(Observer, 9999, 12, 31);
        Observer.Expect('<1WD> evaluate', 'ok 1WD');
        Observer.Expect('<1WD> 9999-12-15 df', 'ok 9999-12-16');
        Observer.Expect('<1WD> 9999-12-15 text', 'ok 9999-12-16');
        Observer.Expect('<1WD> 9999-12-31 df|text', 'The date is not valid.');
        Observer.Expect('<1WD> 9999-12-31 df|code', 'DateInvalid');
        Observer.Expect('<1WD> 9999-12-31 df|reached', 'assigned');
        Observer.Expect('<1WD> 9999-12-31 text|text', 'The date is not valid.');
        Observer.Expect('<1WD> 9999-12-31 text|code', 'DateInvalid');
        Observer.Expect('<1WD> 9999-12-31 text|reached', 'assigned');
        Observer.Verify();
    end;

    [Test]
    procedure PastLastDay_AndBack()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<1D-1D>');
        From(Observer, 9999, 12, 31);
        Formula(Observer, '<1M-1M>');
        From(Observer, 9999, 12, 31);
        Observer.Expect('<1D-1D> evaluate', 'ok 1D-1D');
        Observer.Expect('<1D-1D> 9999-12-31 df|text', 'The date is not valid.');
        Observer.Expect('<1D-1D> 9999-12-31 df|code', 'DateInvalid');
        Observer.Expect('<1D-1D> 9999-12-31 df|reached', 'assigned');
        Observer.Expect('<1D-1D> 9999-12-31 text|text', 'The date is not valid.');
        Observer.Expect('<1D-1D> 9999-12-31 text|code', 'DateInvalid');
        Observer.Expect('<1D-1D> 9999-12-31 text|reached', 'assigned');
        Observer.Expect('<1M-1M> evaluate', 'ok 1M-1M');
        Observer.Expect('<1M-1M> 9999-12-31 df|text', 'The date is not valid.');
        Observer.Expect('<1M-1M> 9999-12-31 df|code', 'DateInvalid');
        Observer.Expect('<1M-1M> 9999-12-31 df|reached', 'assigned');
        Observer.Expect('<1M-1M> 9999-12-31 text|text', 'The date is not valid.');
        Observer.Expect('<1M-1M> 9999-12-31 text|code', 'DateInvalid');
        Observer.Expect('<1M-1M> 9999-12-31 text|reached', 'assigned');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFirstDay_DaysAndWeek()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<-1D>');
        FromFirstDays(Observer);
        Formula(Observer, '<-2D>');
        FromFirstDays(Observer);
        Formula(Observer, '<-1W>');
        FromFirstDays(Observer);
        Observer.Expect('<-1D> evaluate', 'ok -1D');
        Observer.Expect('<-1D> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-1D> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-1D> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-1D> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-1D> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-1D> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-1D> 0001-01-03 df', 'ok 0001-01-02');
        Observer.Expect('<-1D> 0001-01-03 text', 'ok 0001-01-02');
        Observer.Expect('<-2D> evaluate', 'ok -2D');
        Observer.Expect('<-2D> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-2D> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-2D> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-2D> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-2D> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-2D> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-2D> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-2D> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-2D> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-2D> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-2D> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-2D> 0001-01-03 text|reached', 'assigned');
        Observer.Expect('<-1W> evaluate', 'ok -1W');
        Observer.Expect('<-1W> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-1W> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-1W> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-1W> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-1W> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-1W> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-1W> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-1W> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-1W> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-1W> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-1W> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-1W> 0001-01-03 text|reached', 'assigned');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFirstDay_MonthQuarterYear()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<-1M>');
        FromFirstDays(Observer);
        Formula(Observer, '<-1Q>');
        FromFirstDays(Observer);
        Formula(Observer, '<-1Y>');
        FromFirstDays(Observer);
        Observer.Expect('<-1M> evaluate', 'ok -1M');
        Observer.Expect('<-1M> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-1M> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-1M> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-1M> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-1M> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-1M> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-1M> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-1M> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-1M> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-1M> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-1M> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-1M> 0001-01-03 text|reached', 'assigned');
        Observer.Expect('<-1Q> evaluate', 'ok -1Q');
        Observer.Expect('<-1Q> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-1Q> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-1Q> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-1Q> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-1Q> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-1Q> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-1Q> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-1Q> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-1Q> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-1Q> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-1Q> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-1Q> 0001-01-03 text|reached', 'assigned');
        Observer.Expect('<-1Y> evaluate', 'ok -1Y');
        Observer.Expect('<-1Y> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-1Y> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-1Y> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-1Y> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-1Y> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-1Y> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-1Y> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-1Y> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-1Y> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-1Y> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-1Y> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-1Y> 0001-01-03 text|reached', 'assigned');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFirstDay_StartOfWeekAndMonth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<-CW>');
        FromFirstDays(Observer);
        Formula(Observer, '<-CM>');
        FromFirstDays(Observer);
        Observer.Expect('<-CW> evaluate', 'ok -CW');
        Observer.Expect('<-CW> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-CW> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-CW> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-CW> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-CW> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-CW> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-CW> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-CW> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-CW> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-CW> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-CW> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-CW> 0001-01-03 text|reached', 'assigned');
        Observer.Expect('<-CM> evaluate', 'ok -CM');
        Observer.Expect('<-CM> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-CM> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-CM> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-CM> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-CM> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-CM> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-CM> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-CM> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-CM> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-CM> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-CM> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-CM> 0001-01-03 text|reached', 'assigned');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFirstDay_StartOfQuarterAndYear()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<-CQ>');
        FromFirstDays(Observer);
        Formula(Observer, '<-CY>');
        FromFirstDays(Observer);
        Observer.Expect('<-CQ> evaluate', 'ok -CQ');
        Observer.Expect('<-CQ> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-CQ> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-CQ> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-CQ> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-CQ> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-CQ> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-CQ> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-CQ> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-CQ> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-CQ> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-CQ> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-CQ> 0001-01-03 text|reached', 'assigned');
        Observer.Expect('<-CY> evaluate', 'ok -CY');
        Observer.Expect('<-CY> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-CY> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-CY> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-CY> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-CY> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-CY> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-CY> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-CY> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-CY> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-CY> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-CY> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-CY> 0001-01-03 text|reached', 'assigned');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFirstDay_Weekday()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<-WD1>');
        FromFirstDays(Observer);
        Formula(Observer, '<-WD2>');
        FromFirstDays(Observer);
        Formula(Observer, '<-WD7>');
        FromFirstDays(Observer);
        Observer.Expect('<-WD1> evaluate', 'ok -WD1');
        Observer.Expect('<-WD1> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-WD1> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-WD1> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-WD1> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-WD1> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-WD1> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-WD1> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-WD1> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-WD1> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-WD1> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-WD1> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-WD1> 0001-01-03 text|reached', 'assigned');
        Observer.Expect('<-WD2> evaluate', 'ok -WD2');
        Observer.Expect('<-WD2> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-WD2> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-WD2> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-WD2> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-WD2> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-WD2> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-WD2> 0001-01-03 df', 'ok 0001-01-02');
        Observer.Expect('<-WD2> 0001-01-03 text', 'ok 0001-01-02');
        Observer.Expect('<-WD7> evaluate', 'ok -WD7');
        Observer.Expect('<-WD7> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-WD7> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-WD7> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-WD7> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-WD7> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-WD7> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-WD7> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-WD7> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-WD7> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-WD7> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-WD7> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-WD7> 0001-01-03 text|reached', 'assigned');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeFirstDay_AndBack()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<-1D+1D>');
        FromFirstDays(Observer);
        Formula(Observer, '<-1M+1M>');
        FromFirstDays(Observer);
        Observer.Expect('<-1D+1D> evaluate', 'ok -1D+1D');
        Observer.Expect('<-1D+1D> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-1D+1D> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-1D+1D> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-1D+1D> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-1D+1D> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-1D+1D> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-1D+1D> 0001-01-03 df', 'ok 0001-01-03');
        Observer.Expect('<-1D+1D> 0001-01-03 text', 'ok 0001-01-03');
        Observer.Expect('<-1M+1M> evaluate', 'ok -1M+1M');
        Observer.Expect('<-1M+1M> 0001-01-02 df|text', 'The date is not valid.');
        Observer.Expect('<-1M+1M> 0001-01-02 df|code', 'DateInvalid');
        Observer.Expect('<-1M+1M> 0001-01-02 df|reached', 'assigned');
        Observer.Expect('<-1M+1M> 0001-01-02 text|text', 'The date is not valid.');
        Observer.Expect('<-1M+1M> 0001-01-02 text|code', 'DateInvalid');
        Observer.Expect('<-1M+1M> 0001-01-02 text|reached', 'assigned');
        Observer.Expect('<-1M+1M> 0001-01-03 df|text', 'The date is not valid.');
        Observer.Expect('<-1M+1M> 0001-01-03 df|code', 'DateInvalid');
        Observer.Expect('<-1M+1M> 0001-01-03 df|reached', 'assigned');
        Observer.Expect('<-1M+1M> 0001-01-03 text|text', 'The date is not valid.');
        Observer.Expect('<-1M+1M> 0001-01-03 text|code', 'DateInvalid');
        Observer.Expect('<-1M+1M> 0001-01-03 text|reached', 'assigned');
        Observer.Verify();
    end;

    [Test]
    procedure FirstDays_InRangeByDays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<0D>');
        FromFirstDays(Observer);
        Formula(Observer, '<1D>');
        FromFirstDays(Observer);
        Observer.Expect('<0D> evaluate', 'ok 0D');
        Observer.Expect('<0D> 0001-01-02 df', 'ok 0001-01-02');
        Observer.Expect('<0D> 0001-01-02 text', 'ok 0001-01-02');
        Observer.Expect('<0D> 0001-01-03 df', 'ok 0001-01-03');
        Observer.Expect('<0D> 0001-01-03 text', 'ok 0001-01-03');
        Observer.Expect('<1D> evaluate', 'ok 1D');
        Observer.Expect('<1D> 0001-01-02 df', 'ok 0001-01-03');
        Observer.Expect('<1D> 0001-01-02 text', 'ok 0001-01-03');
        Observer.Expect('<1D> 0001-01-03 df', 'ok 0001-01-04');
        Observer.Expect('<1D> 0001-01-03 text', 'ok 0001-01-04');
        Observer.Verify();
    end;

    [Test]
    procedure FirstDays_InRangeByMonth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<1M>');
        FromFirstDays(Observer);
        Formula(Observer, '<CM>');
        FromFirstDays(Observer);
        Observer.Expect('<1M> evaluate', 'ok 1M');
        Observer.Expect('<1M> 0001-01-02 df', 'ok 0001-02-02');
        Observer.Expect('<1M> 0001-01-02 text', 'ok 0001-02-02');
        Observer.Expect('<1M> 0001-01-03 df', 'ok 0001-02-03');
        Observer.Expect('<1M> 0001-01-03 text', 'ok 0001-02-03');
        Observer.Expect('<CM> evaluate', 'ok CM');
        Observer.Expect('<CM> 0001-01-02 df', 'ok 0001-01-31');
        Observer.Expect('<CM> 0001-01-02 text', 'ok 0001-01-31');
        Observer.Expect('<CM> 0001-01-03 df', 'ok 0001-01-31');
        Observer.Expect('<CM> 0001-01-03 text', 'ok 0001-01-31');
        Observer.Verify();
    end;

    [Test]
    procedure LaterBase_OntoFirstDays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Formula(Observer, '<-1M>');
        From(Observer, 1, 2, 2);
        From(Observer, 1, 2, 1);
        Formula(Observer, '<-CM>');
        From(Observer, 1, 1, 15);
        Observer.Expect('<-1M> evaluate', 'ok -1M');
        Observer.Expect('<-1M> 0001-02-02 df', 'ok 0001-01-02');
        Observer.Expect('<-1M> 0001-02-02 text', 'ok 0001-01-02');
        Observer.Expect('<-1M> 0001-02-01 df|text', 'The date is not valid.');
        Observer.Expect('<-1M> 0001-02-01 df|code', 'DateInvalid');
        Observer.Expect('<-1M> 0001-02-01 df|reached', 'assigned');
        Observer.Expect('<-1M> 0001-02-01 text|text', 'The date is not valid.');
        Observer.Expect('<-1M> 0001-02-01 text|code', 'DateInvalid');
        Observer.Expect('<-1M> 0001-02-01 text|reached', 'assigned');
        Observer.Expect('<-CM> evaluate', 'ok -CM');
        Observer.Expect('<-CM> 0001-01-15 df|text', 'The date is not valid.');
        Observer.Expect('<-CM> 0001-01-15 df|code', 'DateInvalid');
        Observer.Expect('<-CM> 0001-01-15 df|reached', 'assigned');
        Observer.Expect('<-CM> 0001-01-15 text|text', 'The date is not valid.');
        Observer.Expect('<-CM> 0001-01-15 text|code', 'DateInvalid');
        Observer.Expect('<-CM> 0001-01-15 text|reached', 'assigned');
        Observer.Verify();
    end;
}
