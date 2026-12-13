// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-calcdate-dateformula-date-method
// Scope: in-scope. CalcDate with a DateFormula (not a text) whose result falls after 9999-12-31, for the units CalcDateOverflow.al
//   does not have in this overload: <1D>, <1W>, <1M>, <1Q>, <1Y> and <CM+1D> from 9999-12-31 and from 9999-12-15; controls that
//   stay in range; the last day itself (<CM> from 9999-12-15, <1Y> from 9998-12-31); the lower end (<-1D> from 0001-01-01,
//   0001-01-02 and 0001-01-03, step by step). Bracketed formulas, so the formula letters do not depend on the language; results
//   are formatted with format 9 (ISO).
// Fixtures used: Probe Observer (codeunit 69160); own object codeunit 82993 "CalcDate Formula Overflow"
// Probe: from al-runner issue 8084 (CalcDate out of range). A DateFormula field stepped in a loop reaches the end of the
//   calendar when a mutation turns the loop's stop condition around.
// Facts (measured by this pull request's CI on 27.5, 28.5 and 29.0, the same on all three):
//   - A result after 9999-12-31 raises 'The date is not valid.' with code DateInvalid, for every unit here, from 9999-12-31 and
//     (for <1M>, <1Q>, <1Y>, <CM+1D>) from 9999-12-15. Results in range are returned: <1D> and <1W> from 9999-12-15, <1M> from
//     9999-11-15.
//   - A result that lands on the last day is returned: <CM> from 9999-12-15 and <1Y> from 9998-12-31 give 9999-12-31.
// Observe round: the three LowerEnd tests end with Observer.Finish() and fail on purpose; the next commit asserts their readings.
//   A first round gave no reading for the lower end: on all three versions the test failed with 'The date is not valid.' on its
//   first statement, a call with the literal 00010101D as an argument, and no procedure of this file was on the call stack below
//   the test. BcDateMethods.al pins that a call with this literal as an argument raises that error. Each test now reads one base,
//   with a TryFunction per step: the literal assigned to a variable, passed as a parameter, formatted and
//   passed to both overloads of CalcDate (DateFormula and text), and the same base made by DMY2Date assigned, formatted and passed
//   to both overloads. All bases are fixed dates, so no reading depends on the day of the run.
// BC versions: 27, 28, 29 by CI
codeunit 82993 "CalcDate Formula Overflow"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Res: Date;
        Reached: Text;

    [TryFunction]
    local procedure TryCalc(DF: DateFormula; Base: Date)
    begin
        Res := CalcDate(DF, Base);
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; FormulaText: Text; Base: Date)
    var
        DF: DateFormula;
        Name: Text;
    begin
        Evaluate(DF, FormulaText);
        Name := FormulaText + ' ' + Format(Base, 0, 9);
        ClearLastError();
        if TryCalc(DF, Base) then
            Observer.Observe(Name, 'ok ' + Format(Res, 0, 9))
        else
            Observer.ObserveError(Name);
    end;

    local procedure Invalid(var Observer: Codeunit "Probe Observer"; FormulaText: Text; Base: Date)
    var
        Name: Text;
    begin
        Run(Observer, FormulaText, Base);
        Name := FormulaText + ' ' + Format(Base, 0, 9);
        Observer.Expect(Name + '|text', 'The date is not valid.');
        Observer.Expect(Name + '|code', 'DateInvalid');
    end;

    local procedure InRange(var Observer: Codeunit "Probe Observer"; FormulaText: Text; Base: Date; Expected: Text)
    begin
        Run(Observer, FormulaText, Base);
        Observer.Expect(FormulaText + ' ' + Format(Base, 0, 9), Expected);
    end;

    // The lower end. The base is the day number in January of the year 1: 1, 2 or 3. No Date near the lower end is touched outside a
    // TryFunction, so a step that fails cannot hide a later one. Reached holds how far a step came: 'start', 'assigned' (the base is
    // in a variable), 'entered' (the called procedure runs), 'calculated' (CalcDate returned), or the date formatted.
    local procedure ObserveLowerEnd(Base: Integer)
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        Step(Observer, 'literal assign', TryLiteralAssign(Base));
        Step(Observer, 'literal parameter', TryLiteralParameter(Base));
        Step(Observer, 'literal format', TryLiteralFormat(Base));
        Step(Observer, 'literal calcdate formula', TryLiteralCalcDateFormula(Base));
        Step(Observer, 'literal calcdate text', TryLiteralCalcDateText(Base));
        Step(Observer, 'dmy2date assign', TryDmyAssign(Base));
        Step(Observer, 'dmy2date format', TryDmyFormat(Base));
        Step(Observer, 'dmy2date calcdate formula', TryDmyCalcDateFormula(Base));
        Step(Observer, 'dmy2date calcdate text', TryDmyCalcDateText(Base));
        Observer.Finish();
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

    local procedure TakeDate(Base: Date)
    begin
        Reached := 'entered';
    end;

    [TryFunction]
    local procedure TryLiteralAssign(Base: Integer)
    var
        D: Date;
    begin
        Reached := 'start';
        case Base of
            1:
                D := 00010101D;
            2:
                D := 00010102D;
            3:
                D := 00010103D;
        end;
        Reached := 'assigned';
    end;

    [TryFunction]
    local procedure TryLiteralParameter(Base: Integer)
    begin
        Reached := 'start';
        case Base of
            1:
                TakeDate(00010101D);
            2:
                TakeDate(00010102D);
            3:
                TakeDate(00010103D);
        end;
    end;

    [TryFunction]
    local procedure TryLiteralFormat(Base: Integer)
    begin
        Reached := 'start';
        case Base of
            1:
                Reached := Format(00010101D, 0, 9);
            2:
                Reached := Format(00010102D, 0, 9);
            3:
                Reached := Format(00010103D, 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryLiteralCalcDateFormula(Base: Integer)
    var
        DF: DateFormula;
        D: Date;
    begin
        Reached := 'start';
        Evaluate(DF, '<-1D>');
        case Base of
            1:
                D := CalcDate(DF, 00010101D);
            2:
                D := CalcDate(DF, 00010102D);
            3:
                D := CalcDate(DF, 00010103D);
        end;
        Reached := 'calculated';
        Reached := Format(D, 0, 9);
    end;

    [TryFunction]
    local procedure TryLiteralCalcDateText(Base: Integer)
    var
        D: Date;
    begin
        Reached := 'start';
        case Base of
            1:
                D := CalcDate('<-1D>', 00010101D);
            2:
                D := CalcDate('<-1D>', 00010102D);
            3:
                D := CalcDate('<-1D>', 00010103D);
        end;
        Reached := 'calculated';
        Reached := Format(D, 0, 9);
    end;

    [TryFunction]
    local procedure TryDmyAssign(Base: Integer)
    var
        D: Date;
    begin
        Reached := 'start';
        D := DMY2Date(Base, 1, 1);
        Reached := 'assigned';
    end;

    [TryFunction]
    local procedure TryDmyFormat(Base: Integer)
    var
        D: Date;
    begin
        Reached := 'start';
        D := DMY2Date(Base, 1, 1);
        Reached := 'assigned';
        Reached := Format(D, 0, 9);
    end;

    [TryFunction]
    local procedure TryDmyCalcDateFormula(Base: Integer)
    var
        DF: DateFormula;
        D: Date;
    begin
        Reached := 'start';
        Evaluate(DF, '<-1D>');
        D := DMY2Date(Base, 1, 1);
        Reached := 'assigned';
        D := CalcDate(DF, D);
        Reached := 'calculated';
        Reached := Format(D, 0, 9);
    end;

    [TryFunction]
    local procedure TryDmyCalcDateText(Base: Integer)
    var
        D: Date;
    begin
        Reached := 'start';
        D := DMY2Date(Base, 1, 1);
        Reached := 'assigned';
        D := CalcDate('<-1D>', D);
        Reached := 'calculated';
        Reached := Format(D, 0, 9);
    end;

    [Test]
    procedure DateFormula_PastLastDay()
    var
        Observer: Codeunit "Probe Observer";
        Last: Date;
    begin
        Last := DMY2Date(31, 12, 9999);
        Invalid(Observer, '<1D>', Last);
        Invalid(Observer, '<1W>', Last);
        Invalid(Observer, '<1M>', Last);
        Invalid(Observer, '<1Q>', Last);
        Invalid(Observer, '<1Y>', Last);
        Invalid(Observer, '<CM+1D>', Last);
        Observer.Verify();
    end;

    [Test]
    procedure DateFormula_FromMidDecember9999()
    var
        Observer: Codeunit "Probe Observer";
        Mid: Date;
    begin
        Mid := DMY2Date(15, 12, 9999);
        InRange(Observer, '<1D>', Mid, 'ok 9999-12-16');
        InRange(Observer, '<1W>', Mid, 'ok 9999-12-22');
        Invalid(Observer, '<1M>', Mid);
        Invalid(Observer, '<1Q>', Mid);
        Invalid(Observer, '<1Y>', Mid);
        Invalid(Observer, '<CM+1D>', Mid);
        InRange(Observer, '<1M>', DMY2Date(15, 11, 9999), 'ok 9999-12-15');
        Observer.Verify();
    end;

    [Test]
    procedure DateFormula_OntoLastDay()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InRange(Observer, '<CM>', DMY2Date(15, 12, 9999), 'ok 9999-12-31');
        InRange(Observer, '<1Y>', DMY2Date(31, 12, 9998), 'ok 9999-12-31');
        Observer.Verify();
    end;

    [Test]
    procedure LowerEnd_Base00010101_EachStep()
    begin
        ObserveLowerEnd(1);
    end;

    [Test]
    procedure LowerEnd_Base00010102_EachStep()
    begin
        ObserveLowerEnd(2);
    end;

    [Test]
    procedure LowerEnd_Base00010103_EachStep()
    begin
        ObserveLowerEnd(3);
    end;
}
