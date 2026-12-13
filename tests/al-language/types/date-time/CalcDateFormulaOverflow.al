// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-calcdate-dateformula-date-method
// Scope: in-scope. CalcDate with a DateFormula (not a text) whose result falls after 9999-12-31, for the units CalcDateOverflow.al
//   does not have in this overload: <1D>, <1W>, <1M>, <1Q>, <1Y> and <CM+1D> from 9999-12-31 and from 9999-12-15; controls that
//   stay in range; the last day itself (<CM> from 9999-12-15, <1Y> from 9998-12-31); the lower end (<-1D> from 0001-01-01,
//   0001-01-02 and 0001-01-03). Bracketed formulas, so the formula letters do not depend on the language; results are formatted with
//   format 9 (ISO).
// Fixtures used: Probe Observer (codeunit 69160); own object codeunit 82993 "CalcDate Formula Overflow"
// Probe: from al-runner issue 8084 (CalcDate out of range). A DateFormula field stepped in a loop reaches the end of the
//   calendar when a mutation turns the loop's stop condition around.
// Facts (measured by this pull request's CI on 27.5, 28.5 and 29.0, the same on all three):
//   - A result after 9999-12-31 raises 'The date is not valid.' with code DateInvalid, for every unit here, from 9999-12-31 and
//     (for <1M>, <1Q>, <1Y>, <CM+1D>) from 9999-12-15. Results in range are returned: <1D> and <1W> from 9999-12-15, <1M> from
//     9999-11-15.
// Observe round: DateFormula_OntoLastDay and DateFormula_BeforeFirstDay end with Observer.Finish() and fail on purpose; the next
//   commit asserts their readings. All bases are fixed dates, so no reading depends on the day of the run.
// BC versions: 27, 28, 29 by CI
codeunit 82993 "CalcDate Formula Overflow"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Res: Date;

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
        Run(Observer, '<CM>', DMY2Date(15, 12, 9999));
        Run(Observer, '<1Y>', DMY2Date(31, 12, 9998));
        Observer.Finish();
    end;

    [Test]
    procedure DateFormula_BeforeFirstDay()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, '<-1D>', 00010101D);
        Run(Observer, '<-1D>', 00010102D);
        Run(Observer, '<-1D>', 00010103D);
        Observer.Finish();
    end;
}
