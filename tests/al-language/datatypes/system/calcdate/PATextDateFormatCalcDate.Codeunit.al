// Observe-only probes (writer A). Rows: Format milliseconds/standard numbers, Trim, text edge functions, DelChr,
// time zone of CreateDateTime, closing dates, Date2DWY, CalcDate, DateFormula Evaluate, Format strings, Option format.
codeunit 56912 "PA Text Date Format CalcDate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Dates_CalcDate_Formulas()
    var
        O: Codeunit "Probe Observer";
        Mon: Date;
        Wed: Date;
    begin
        Mon := DMY2Date(15, 1, 2024);
        Wed := DMY2Date(17, 1, 2024);
        O.Observe('wd1_on_monday', CalcD('<WD1>', Mon));
        O.Observe('plus_wd1_on_monday', CalcD('<+WD1>', Mon));
        O.Observe('minus_wd1_on_monday', CalcD('<-WD1>', Mon));
        O.Observe('wd1_on_wednesday', CalcD('<WD1>', Wed));
        O.Observe('minus_wd1_on_wednesday', CalcD('<-WD1>', Wed));
        O.Observe('wd3_on_wednesday', CalcD('<WD3>', Wed));
        O.Observe('wd7_on_monday', CalcD('<WD7>', Mon));
        O.Observe('lowercase_cm', CalcD('<cm>', Mon));
        O.Observe('lowercase_1d', CalcD('<1d>', Mon));
        O.Observe('upper_cm', CalcD('<CM>', Mon));
        O.Observe('term_no_sign_second', CalcD('<1D1W>', Mon));
        O.Observe('term_sign_second', CalcD('<1D+1W>', Mon));
        O.Observe('minus_then_term', CalcD('<-1D1M>', Mon));
        O.Observe('cm_plus_1d', CalcD('<CM+1D>', Mon));
        O.Observe('cq', CalcD('<CQ>', Mon));
        O.Observe('cy', CalcD('<CY>', Mon));
        O.Observe('minus_cy', CalcD('<-CY>', Mon));
        O.Observe('1m_from_jan31', CalcD('<1M>', DMY2Date(31, 1, 2024)));
        O.Observe('1y_from_feb29', CalcD('<1Y>', DMY2Date(29, 2, 2024)));
        O.Observe('closing_date_base', CalcDClosing('<1D>'));
        O.Observe('closing_date_base_cm', CalcDClosing('<CM>'));
        O.Observe('undefined_date_base', CalcD('<1D>', 0D));
        O.Observe('undefined_date_base_cm', CalcD('<CM>', 0D));
        O.Observe('empty_formula', CalcD('', Mon));
        O.Observe('wd_with_number_8', CalcD('<WD8>', Mon));
        O.Expect('wd1_on_monday', '2024-01-22');
        O.Expect('plus_wd1_on_monday', '2024-01-22');
        O.Expect('minus_wd1_on_monday', '2024-01-08');
        O.Expect('wd1_on_wednesday', '2024-01-22');
        O.Expect('minus_wd1_on_wednesday', '2024-01-15');
        O.Expect('wd3_on_wednesday', '2024-01-24');
        O.Expect('wd7_on_monday', '2024-01-21');
        O.Expect('lowercase_cm', '2024-01-31');
        O.Expect('lowercase_1d', '2024-01-16');
        O.Expect('upper_cm', '2024-01-31');
        O.Expect('term_no_sign_second', 'ERR:The date formula ''1D1W'' must include plus (+) or minus (-)./Evaluate');
        O.Expect('term_sign_second', '2024-01-23');
        O.Expect('minus_then_term', 'ERR:The date formula ''-1D1M'' must include plus (+) or minus (-)./Evaluate');
        O.Expect('cm_plus_1d', '2024-02-01');
        O.Expect('cq', '2024-03-31');
        O.Expect('cy', '2024-12-31');
        O.Expect('minus_cy', '2024-01-01');
        O.Expect('1m_from_jan31', '2024-02-29');
        O.Expect('1y_from_feb29', '2025-02-28');
        O.Expect('closing_date_base', '2024-01-01');
        O.Expect('closing_date_base_cm', '2023-12-31');
        O.Expect('undefined_date_base', 'ERR:You cannot base a date calculation on an undefined date.\\Date: 0D\Formula: 1D./Argument');
        O.Expect('undefined_date_base_cm', 'ERR:You cannot base a date calculation on an undefined date.\\Date: 0D\Formula: CM./Argument');
        O.Expect('empty_formula', '2024-01-15');
        O.Expect('wd_with_number_8', 'ERR:The date formula ''WD8'' contains a number that is too large.\\The number must be in the range 1 - 7./Evaluate');
        O.Verify();
    end;

    local procedure CalcD(F: Text; D: Date): Text
    var
        R: Date;
    begin
        if CalcDF(F, D, R) then
            exit(Format(R, 0, 9));
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure CalcDF(F: Text; D: Date; var R: Date)
    begin
        R := CalcDate(F, D);
    end;

    local procedure CalcDClosing(F: Text): Text
    var
        R: Date;
    begin
        if CalcDClosingF(F, R) then
            exit(Format(R, 0, 9));
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure CalcDClosingF(F: Text; var R: Date)
    begin
        R := CalcDate(F, ClosingDate(DMY2Date(31, 12, 2023)));
    end;

    [Test]
    procedure Dates_CalcDate_OmittedBase()
    var
        O: Codeunit "Probe Observer";
        Saved: Date;
    begin
        Saved := WorkDate();
        WorkDate(DMY2Date(15, 1, 2000));
        O.Observe('omitted_base_plus_0D_vs_workdate_2000', Format(CalcDate('<0D>')));
        O.Observe('omitted_base_is_today_diff', Format(CalcDate('<0D>') - Today()));
        O.Observe('omitted_base_is_workdate_diff', Format(CalcDate('<0D>') - WorkDate()));
        WorkDate(Saved);
        O.Expect('omitted_base_plus_0D_vs_workdate_2000', Format(Today()));
        O.Expect('omitted_base_is_today_diff', '0');
        O.Expect('omitted_base_is_workdate_diff', Format(Today() - DMY2Date(15, 1, 2000)));
        O.Verify();
    end;
}
