// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-calcdate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 73146
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: CalcDate and Evaluate(DateFormula) with a formula text that has an angle bracket in the MIDDLE or around one part only (5D+<1D>, <5D>+1D, <5D>+<1D>, 5D+<1D, 5D+1D>), and with a text
// that is a date and not a formula (10/16/26 and other spellings). The one-bracket forms at the ends of the text are drafted in issue 136 (drafts/p136/P136Text.al); this file adds the others.
// Base date 15 January 2024 (a fixed date).
// BC versions: 29 (27 and 28 by CI)

codeunit 57048 "LT P128 CalcDate Form Evaluate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Eval(var Observer: Codeunit "Probe Observer"; Name: Text; F: Text)
    var
        DF: DateFormula;
        Ok: Boolean;
    begin
        Ok := Evaluate(DF, F);
        Observer.Observe(Name, Format(Ok) + '|' + Format(DF));
    end;

    [Test]
    procedure P128_Evaluate_DateFormula_BracketInTheMiddle()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Eval(Observer, '5D+<1D>', '5D+<1D>');
        Eval(Observer, '<5D>+1D', '<5D>+1D');
        Eval(Observer, '<5D>+<1D>', '<5D>+<1D>');
        Eval(Observer, '<5D+<1D>>', '<5D+<1D>>');
        Eval(Observer, '5D+<1D', '5D+<1D');
        Eval(Observer, '5D+1D>', '5D+1D>');
        Eval(Observer, '1M+<CM>', '1M+<CM>');
        Eval(Observer, '-<1D>', '-<1D>');
        Observer.Expect('5D+<1D>', 'Yes|5D+1D');
        Observer.Expect('<5D>+1D', 'Yes|5D+1D');
        Observer.Expect('<5D>+<1D>', 'Yes|5D+1D');
        Observer.Expect('<5D+<1D>>', 'Yes|5D+1D');
        Observer.Expect('5D+<1D', 'Yes|5D+1D');
        Observer.Expect('5D+1D>', 'Yes|5D+1D');
        Observer.Expect('1M+<CM>', 'Yes|1M+CM');
        Observer.Expect('-<1D>', 'Yes|-1D');
        Observer.Verify();
    end;





    [Test]
    procedure P128_Evaluate_DateFormula_DateText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Eval(Observer, '10/16/26', '10/16/26');
        Eval(Observer, '16/10/26', '16/10/26');
        Eval(Observer, '10/16/2026', '10/16/2026');
        Eval(Observer, '2026-10-16', '2026-10-16');
        Eval(Observer, '161026', '161026');
        Eval(Observer, '10-16-26', '10-16-26');
        Eval(Observer, 'Format of a date', Format(20261016D));
        Eval(Observer, 'Format of a date 9', Format(20261016D, 0, 9));
        Observer.Expect('10/16/26', 'No|');
        Observer.Expect('16/10/26', 'No|');
        Observer.Expect('10/16/2026', 'No|');
        Observer.Expect('2026-10-16', 'No|');
        Observer.Expect('161026', 'No|');
        Observer.Expect('10-16-26', 'No|');
        Observer.Expect('Format of a date', 'No|');
        Observer.Expect('Format of a date 9', 'No|');
        Observer.Verify();
    end;
}
