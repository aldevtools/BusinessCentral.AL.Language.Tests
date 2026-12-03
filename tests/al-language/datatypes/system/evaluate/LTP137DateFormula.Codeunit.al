// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-calcdate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: date formula texts with angle brackets inside the text (8D+<1D>, <8D+<1D>>, <8D>+<1D>, <8D><1D>, brackets around one part): Evaluate into a DateFormula (result, stored formula, the date it gives from 2024-01-31) and CalcDate(Text, Date) (the date or the error text and code)
// BC versions: 29 (27 and 28 by CI)

codeunit 74431 "LT P137 Date Formula"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryCalc(Txt: Text; var Result: Date)
    begin
        Result := CalcDate(Txt, 20240131D);
    end;

    local procedure Ev(var Observer: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        F: DateFormula;
        Ok: Boolean;
        R: Date;
        Applied: Text;
    begin
        Ok := Evaluate(F, Txt);
        Applied := '';
        if Ok then begin
            if TryCalc(Format(F), R) then
                Applied := Format(R, 0, 9)
            else begin
                Applied := 'calc error:' + GetLastErrorText();
                ClearLastError();
            end;
        end;
        Observer.Observe(Name, CopyStr(Format(Ok) + '|[' + Format(F) + ']|' + Applied, 1, 800));
    end;

    [Test]
    procedure P137_Evaluate_BracketsInsideTheText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Ev(Observer, 'ev_8d_plus_1d_brackets', '8D+<1D>');
        Ev(Observer, 'ev_outer_and_inner', '<8D+<1D>>');
        Ev(Observer, 'ev_two_bracketed_parts', '<8D>+<1D>');
        Ev(Observer, 'ev_two_bracketed_no_sign', '<8D><1D>');
        Ev(Observer, 'ev_first_bracketed', '<8D>+1D');
        Ev(Observer, 'ev_second_bracketed_minus', '8D-<1D>');
        Ev(Observer, 'ev_cm_plus_bracketed', 'CM+<1D>');
        Ev(Observer, 'ev_bracketed_cm_plus', '<CM>+1D');
        Ev(Observer, 'ev_unclosed_inner', '8D+<1D');
        Ev(Observer, 'ev_unopened_inner', '8D+1D>');
        Ev(Observer, 'ev_empty_inner', '8D+<>');
        Ev(Observer, 'ev_empty_brackets', '<>');
        Ev(Observer, 'ev_reversed', '>8D<');
        Ev(Observer, 'ev_double', '<<8D>>');
        Ev(Observer, 'ev_bracket_then_text', '<1D>1W');
        Ev(Observer, 'ev_text_then_bracket', '1D<1W>');
        Observer.Expect('ev_8d_plus_1d_brackets', 'Yes|[8D+1D]|2024-02-09');
        Observer.Expect('ev_outer_and_inner', 'Yes|[8D+1D]|2024-02-09');
        Observer.Expect('ev_two_bracketed_parts', 'Yes|[8D+1D]|2024-02-09');
        Observer.Expect('ev_two_bracketed_no_sign', 'No|[]|');
        Observer.Expect('ev_first_bracketed', 'Yes|[8D+1D]|2024-02-09');
        Observer.Expect('ev_second_bracketed_minus', 'Yes|[8D-1D]|2024-02-07');
        Observer.Expect('ev_cm_plus_bracketed', 'Yes|[CM+1D]|2024-02-01');
        Observer.Expect('ev_bracketed_cm_plus', 'Yes|[CM+1D]|2024-02-01');
        Observer.Expect('ev_unclosed_inner', 'Yes|[8D+1D]|2024-02-09');
        Observer.Expect('ev_unopened_inner', 'Yes|[8D+1D]|2024-02-09');
        Observer.Expect('ev_empty_inner', 'No|[]|');
        Observer.Expect('ev_empty_brackets', 'Yes|[]|2024-01-31');
        Observer.Expect('ev_reversed', 'Yes|[8D]|2024-02-08');
        Observer.Expect('ev_double', 'Yes|[8D]|2024-02-08');
        Observer.Expect('ev_bracket_then_text', 'No|[]|');
        Observer.Expect('ev_text_then_bracket', 'No|[]|');
        Observer.Verify();
    end;
}
