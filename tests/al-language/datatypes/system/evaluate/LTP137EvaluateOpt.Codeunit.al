// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Evaluate(OptionField, Text) for table option fields whose OptionCaption differs from OptionMembers: by member name, by caption, by ordinal in and out of range, case, blanks, empty text; the boolean result, the value kept and its ordinal; Evaluate with the result unused (error text and code); a field with no OptionCaption and three members given '3'
// BC versions: 29 (27 and 28 by CI)

table 74427 "LT P137 Opt Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Cap; Option)
        {
            OptionMembers = Alpha,Beta,Gamma,Delta;
            OptionCaption = 'Uno,Dos,Tres,Cuatro';
        }
        field(3; Three; Option)
        {
            OptionMembers = A,B,C;
        }
        field(4; Blank; Option)
        {
            OptionMembers = " ",First,Second;
            OptionCaption = ' ,Primero,Segundo';
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 74428 "LT P137 Evaluate Opt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure EvalCap(var Observer: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        Row: Record "LT P137 Opt Row";
        Ok: Boolean;
    begin
        Row.Cap := Row.Cap::Gamma;
        Ok := Evaluate(Row.Cap, Txt);
        Observer.Observe(Name, Format(Ok) + '|' + Format(Row.Cap) + '|' + Format(Row.Cap, 0, 2));
    end;

    local procedure EvalThree(var Observer: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        Row: Record "LT P137 Opt Row";
        Ok: Boolean;
    begin
        Row.Three := Row.Three::B;
        Ok := Evaluate(Row.Three, Txt);
        Observer.Observe(Name, Format(Ok) + '|' + Format(Row.Three) + '|' + Format(Row.Three, 0, 2));
    end;

    local procedure EvalBlank(var Observer: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        Row: Record "LT P137 Opt Row";
        Ok: Boolean;
    begin
        Row.Blank := Row.Blank::Second;
        Ok := Evaluate(Row.Blank, Txt);
        Observer.Observe(Name, Format(Ok) + '|' + Format(Row.Blank) + '|' + Format(Row.Blank, 0, 2));
    end;

    [TryFunction]
    local procedure TryEvalCap(var Row: Record "LT P137 Opt Row"; Txt: Text)
    begin
        Evaluate(Row.Cap, Txt);
    end;

    [TryFunction]
    local procedure TryEvalThree(var Row: Record "LT P137 Opt Row"; Txt: Text)
    begin
        Evaluate(Row.Three, Txt);
    end;

    [Test]
    procedure P137_Evaluate_OptionFieldWithCaption_ByName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        EvalCap(Observer, 'cap_member', 'Alpha');
        EvalCap(Observer, 'cap_member_lower', 'alpha');
        EvalCap(Observer, 'cap_member_upper', 'DELTA');
        EvalCap(Observer, 'cap_member_blanks', '  Beta  ');
        EvalCap(Observer, 'cap_caption', 'Uno');
        EvalCap(Observer, 'cap_caption_lower', 'uno');
        EvalCap(Observer, 'cap_caption_last', 'Cuatro');
        EvalCap(Observer, 'cap_caption_blanks', ' Dos ');
        EvalCap(Observer, 'cap_unknown', 'Zzz');
        EvalCap(Observer, 'cap_partial', 'Alp');
        EvalCap(Observer, 'cap_list', 'Alpha,Beta');
        EvalCap(Observer, 'cap_empty', '');
        EvalCap(Observer, 'cap_blank', ' ');
        Observer.Expect('cap_member', 'Yes|Uno|0');
        Observer.Expect('cap_member_lower', 'Yes|Uno|0');
        Observer.Expect('cap_member_upper', 'Yes|Cuatro|3');
        Observer.Expect('cap_member_blanks', 'Yes|Dos|1');
        Observer.Expect('cap_caption', 'Yes|Uno|0');
        Observer.Expect('cap_caption_lower', 'Yes|Uno|0');
        Observer.Expect('cap_caption_last', 'Yes|Cuatro|3');
        Observer.Expect('cap_caption_blanks', 'Yes|Dos|1');
        Observer.Expect('cap_unknown', 'No|Tres|2');
        Observer.Expect('cap_partial', 'No|Tres|2');
        Observer.Expect('cap_list', 'No|Tres|2');
        Observer.Expect('cap_empty', 'No|Tres|2');
        Observer.Expect('cap_blank', 'No|Tres|2');
        Observer.Verify();
    end;

    [Test]
    procedure P137_Evaluate_OptionFieldWithCaption_ByOrdinal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        EvalCap(Observer, 'cap_0', '0');
        EvalCap(Observer, 'cap_1', '1');
        EvalCap(Observer, 'cap_3', '3');
        EvalCap(Observer, 'cap_4', '4');
        EvalCap(Observer, 'cap_5', '5');
        EvalCap(Observer, 'cap_minus_1', '-1');
        EvalCap(Observer, 'cap_plus_1', '+1');
        EvalCap(Observer, 'cap_00', '00');
        EvalCap(Observer, 'cap_1_blanks', ' 1 ');
        EvalCap(Observer, 'cap_1_point_0', '1.0');
        EvalCap(Observer, 'cap_big', '2147483647');
        EvalCap(Observer, 'cap_overflow', '2147483648');
        Observer.Expect('cap_0', 'Yes|Uno|0');
        Observer.Expect('cap_1', 'Yes|Dos|1');
        Observer.Expect('cap_3', 'Yes|Cuatro|3');
        Observer.Expect('cap_4', 'Yes|4|4');
        Observer.Expect('cap_5', 'Yes|5|5');
        Observer.Expect('cap_minus_1', 'No|Tres|2');
        Observer.Expect('cap_plus_1', 'Yes|Dos|1');
        Observer.Expect('cap_00', 'Yes|Uno|0');
        Observer.Expect('cap_1_blanks', 'Yes|Dos|1');
        Observer.Expect('cap_1_point_0', 'No|Tres|2');
        Observer.Expect('cap_big', 'Yes|2147483647|2147483647');
        Observer.Expect('cap_overflow', 'No|Tres|2');
        Observer.Verify();
    end;

    [Test]
    procedure P137_Evaluate_OptionFieldWithoutCaption()
    var
        Observer: Codeunit "Probe Observer";
    begin
        EvalThree(Observer, 'three_a', 'A');
        EvalThree(Observer, 'three_lower', 'c');
        EvalThree(Observer, 'three_0', '0');
        EvalThree(Observer, 'three_2', '2');
        EvalThree(Observer, 'three_3', '3');
        EvalThree(Observer, 'three_4', '4');
        EvalThree(Observer, 'three_minus', '-1');
        EvalThree(Observer, 'three_unknown', 'D');
        EvalThree(Observer, 'three_empty', '');
        EvalBlank(Observer, 'blank_first', 'First');
        EvalBlank(Observer, 'blank_caption', 'Primero');
        EvalBlank(Observer, 'blank_caption_second', 'segundo');
        EvalBlank(Observer, 'blank_empty', '');
        EvalBlank(Observer, 'blank_space', ' ');
        EvalBlank(Observer, 'blank_0', '0');
        EvalBlank(Observer, 'blank_3', '3');
        Observer.Expect('three_a', 'Yes|A|0');
        Observer.Expect('three_lower', 'Yes|C|2');
        Observer.Expect('three_0', 'Yes|A|0');
        Observer.Expect('three_2', 'Yes|C|2');
        Observer.Expect('three_3', 'Yes|3|3');
        Observer.Expect('three_4', 'Yes|4|4');
        Observer.Expect('three_minus', 'No|B|1');
        Observer.Expect('three_unknown', 'No|B|1');
        Observer.Expect('three_empty', 'No|B|1');
        Observer.Expect('blank_first', 'Yes|Primero|1');
        Observer.Expect('blank_caption', 'Yes|Primero|1');
        Observer.Expect('blank_caption_second', 'Yes|Segundo|2');
        Observer.Expect('blank_empty', 'Yes| |0');
        Observer.Expect('blank_space', 'Yes| |0');
        Observer.Expect('blank_0', 'Yes| |0');
        Observer.Expect('blank_3', 'Yes|3|3');
        Observer.Verify();
    end;

    [Test]
    procedure P137_Evaluate_OptionFieldResultUnused()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P137 Opt Row";
    begin
        Row.Cap := Row.Cap::Beta;
        if TryEvalCap(Row, 'Zzz') then
            Observer.Observe('cap_unknown', 'ok|' + Format(Row.Cap))
        else begin
            Observer.Observe('cap_unknown', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode() + '|' + Format(Row.Cap));
            ClearLastError();
        end;
        if TryEvalThree(Row, '9x') then
            Observer.Observe('three_unknown', 'ok|' + Format(Row.Three))
        else begin
            Observer.Observe('three_unknown', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
        if TryEvalCap(Row, '') then
            Observer.Observe('cap_empty', 'ok|' + Format(Row.Cap))
        else begin
            Observer.Observe('cap_empty', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
        if TryEvalCap(Row, 'Dos') then
            Observer.Observe('cap_caption', 'ok|' + Format(Row.Cap, 0, 2))
        else begin
            Observer.Observe('cap_caption', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
        if TryEvalThree(Row, '3') then
            Observer.Observe('three_3', 'ok|' + Format(Row.Three, 0, 2))
        else begin
            Observer.Observe('three_3', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
        Observer.Expect('cap_unknown', 'error:''Zzz'' is not an option. The existing options are: Uno,Dos,Tres,Cuatro|InvalidOptionString|Dos');
        Observer.Expect('three_unknown', 'error:''9x'' is not an option. The existing options are: A,B,C|InvalidOptionString');
        Observer.Expect('cap_empty', 'error:'''' is not an option. The existing options are: Uno,Dos,Tres,Cuatro|InvalidOptionString');
        Observer.Expect('cap_caption', 'ok|1');
        Observer.Expect('three_3', 'ok|3');
        Observer.Verify();
    end;

    local procedure Forms(Name: Text; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe(Name + '|true', GetLastErrorText(true));
        Observer.Observe(Name + '|false', GetLastErrorText(false));
        Observer.Observe(Name + '|default', GetLastErrorText());
        Observer.Observe(Name + '|code', GetLastErrorCode());
        ClearLastError();
    end;

    [Test]
    procedure Flag_EvaluateAndOverflow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P70 Row";
        Num: Integer;
        Dt: Date;
        Short: Text[5];
        Big: Text;
    begin
        asserterror Evaluate(Num, 'abc');
        Observer.ObserveError('eval_int');
        asserterror Evaluate(Num, 'abc');
        Forms('eval_int', Observer);
        Num := 0;
        Big := 'Secret999';
        asserterror Evaluate(Num, Big);
        Observer.ObserveError('eval_int_var');
        asserterror Evaluate(Num, Big);
        Forms('eval_int_var', Observer);
        asserterror Evaluate(Dt, 'notadate');
        Observer.ObserveError('eval_date');
        asserterror Evaluate(Dt, 'notadate');
        Forms('eval_date', Observer);
        asserterror Row.Name := 'This text is much too long';
        Observer.ObserveError('overflow_field');
        asserterror Row.Name := 'This text is much too long';
        Forms('overflow_field', Observer);
        asserterror Short := Big;
        Observer.ObserveError('overflow_var');
        asserterror Short := Big;
        Forms('overflow_var', Observer);
        Observer.Expect('eval_int|text', 'The value "abc" can''t be evaluated into type Integer.');
        Observer.Expect('eval_int|code', 'Evaluate');
        Observer.Expect('eval_int|true', 'The value "<redacted>" can''t be evaluated into type Integer.');
        Observer.Expect('eval_int|false', 'The value "abc" can''t be evaluated into type Integer.');
        Observer.Expect('eval_int|default', 'The value "abc" can''t be evaluated into type Integer.');
        Observer.Expect('eval_int|code', 'Evaluate');
        Observer.Expect('eval_int_var|text', 'The value "Secret999" can''t be evaluated into type Integer.');
        Observer.Expect('eval_int_var|code', 'Evaluate');
        Observer.Expect('eval_int_var|true', 'The value "<redacted>" can''t be evaluated into type Integer.');
        Observer.Expect('eval_int_var|false', 'The value "Secret999" can''t be evaluated into type Integer.');
        Observer.Expect('eval_int_var|default', 'The value "Secret999" can''t be evaluated into type Integer.');
        Observer.Expect('eval_int_var|code', 'Evaluate');
        Observer.Expect('eval_date|text', 'The format of the Date ''notadate'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('eval_date|code', 'Evaluate');
        Observer.Expect('eval_date|true', 'The format of the Date ''<redacted>'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('eval_date|false', 'The format of the Date ''notadate'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('eval_date|default', 'The format of the Date ''notadate'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('eval_date|code', 'Evaluate');
        Observer.Expect('overflow_field|text', 'The length of the string is 26, but it must be less than or equal to 10 characters. Value: This text is much too long');
        Observer.Expect('overflow_field|code', 'StringLengthExceeded');
        Observer.Expect('overflow_field|true', 'The length of the string is 26, but it must be less than or equal to 10 characters. Value: <redacted>');
        Observer.Expect('overflow_field|false', 'The length of the string is 26, but it must be less than or equal to 10 characters. Value: This text is much too long');
        Observer.Expect('overflow_field|default', 'The length of the string is 26, but it must be less than or equal to 10 characters. Value: This text is much too long');
        Observer.Expect('overflow_field|code', 'StringLengthExceeded');
        Observer.Expect('overflow_var|text', 'The length of the string is 9, but it must be less than or equal to 5 characters. Value: Secret999');
        Observer.Expect('overflow_var|code', 'StringLengthExceeded');
        Observer.Expect('overflow_var|true', 'The length of the string is 9, but it must be less than or equal to 5 characters. Value: <redacted>');
        Observer.Expect('overflow_var|false', 'The length of the string is 9, but it must be less than or equal to 5 characters. Value: Secret999');
        Observer.Expect('overflow_var|default', 'The length of the string is 9, but it must be less than or equal to 5 characters. Value: Secret999');
        Observer.Expect('overflow_var|code', 'StringLengthExceeded');
        Observer.Verify();
    end;

    // ---- Writer QX (DemoTool items 1, 2, 3, 6): objects 87560-87570 below ----

    local procedure QxRunInstanceImport(XmlportId: Integer; Content: Text): Boolean
    var
        Job: Record "LT AG XP Job" temporary;
        OutS: OutStream;
    begin
        Job.Id := XmlportId;
        Job.Insert();
        Job.Content.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Content);
        Job.Modify();
        Commit();
        exit(Codeunit.Run(Codeunit::"LT QX XP Instance Runner", Job));
    end;

    local procedure QxOutcome(Name: Text; Ok: Boolean)
    begin
        Observer.Observe(Name + ' ok', Format(Ok));
        if GetLastErrorText() <> '' then begin
            Observer.Observe(Name + ' error', GetLastErrorText());
            Observer.Observe(Name + ' code', GetLastErrorCode());
            ClearLastError();
        end;
    end;

    local procedure QxCurrencyRows(): Text
    var
        Cur: Record "LT QX XP Currency";
        Result: Text;
    begin
        if Cur.FindSet() then
            repeat
                Result += '[' + Cur.Code + '|' + Cur.Iso + '|' + Format(Cur.LocPrec, 0, 9) + '|' + Format(Cur.AmtRnd, 0, 9) + '|' + Format(Cur.RndType) + '|' +
                    Format(Cur.XRate) + '|' + Format(Cur.Emu) + '|' + Cur.DecPl + '|' + Format(Cur.Validated) + ']';
            until Cur.Next() = 0;
        exit(Result);
    end;

    local procedure QxObserveCurrencyImport(Name: Text; Content: Text)
    var
        Cur: Record "LT QX XP Currency";
    begin
        Cur.DeleteAll();
        Commit();
        QxOutcome(Name, QxRunInstanceImport(Xmlport::"LT QX XP Currency", Content));
        Observer.Observe(Name + ' rows', QxCurrencyRows());
    end;

    // Item 6: Format = VariableText, DefaultFieldsValidation = false, FieldSeparator ';', FieldDelimiter '<None>': text elements with
    // MinOccurs = Zero whose OnAfterAssignVariable does Evaluate(Decimal field, text, 9), field elements with MinOccurs = Zero; a line with
    // every column, a line that ends early, empty columns, a comma decimal, a CR LF line end, a last line without a line end.
    [Test]
    procedure QX_VariableText_TextElementEvaluateAndShortLines()
    var
        Cr: Char;
        Lf: Text;
        CrLf: Text;
    begin
        Cr := 10;
        Lf += Cr;
        Cr := 13;
        CrLf += Cr;
        CrLf += Lf;
        QxObserveCurrencyImport('full and short', 'AED;784;0.25;0.01;0;100;0;02:02' + Lf + 'AUD;036;1;0.01' + Lf + 'BGN;975' + Lf);
        QxObserveCurrencyImport('no last line end', 'AED;784;0.25;0.01;2;100;1;02:05');
        QxObserveCurrencyImport('crlf', 'AED;784;0.25;0.01;0;100;0;02:02' + CrLf + 'AUD;036;1;0.01' + CrLf);
        QxObserveCurrencyImport('empty text column', 'AED;784;;0.01;0;100;0;02:02' + Lf);
        QxObserveCurrencyImport('comma decimal', 'AED;784;0,25;0.01;0;100;0;02:02' + Lf);
        QxObserveCurrencyImport('option by name', 'AED;784;0.25;0.01;Up;100;No;02:02' + Lf);
        QxObserveCurrencyImport('too many columns', 'AED;784;0.25;0.01;0;100;0;02:02;extra' + Lf);
        QxObserveCurrencyImport('empty line between', 'AED;784;0.25;0.01;0;100;0;02:02' + Lf + Lf + 'AUD;036;1;0.01' + Lf);
        Observer.Ignore('full and short ok');
        Observer.Ignore('full and short error');
        Observer.Ignore('full and short code');
        Observer.Ignore('full and short rows');
        Observer.Expect('no last line end ok', 'Yes');
        Observer.Expect('no last line end rows', '[AED|784|0.25|0.01|Down|100|Yes|02:05|No]');
        Observer.Expect('crlf ok', 'Yes');
        Observer.Expect('crlf rows', '[AED|784|0.25|0.01|Nearest|100|No|02:02|No][AUD|036|1|0.01|Nearest|0|No||No]');
        Observer.Expect('empty text column ok', 'No');
        Observer.Expect('empty text column error', 'The value "" can''t be evaluated into type Decimal.');
        Observer.Expect('empty text column code', 'Evaluate');
        Observer.Expect('empty text column rows', '');
        Observer.Expect('comma decimal ok', 'No');
        Observer.Expect('comma decimal error', 'The value "0,25" can''t be evaluated into type Decimal.');
        Observer.Expect('comma decimal code', 'Evaluate');
        Observer.Expect('comma decimal rows', '');
        Observer.Expect('option by name ok', 'Yes');
        Observer.Expect('option by name rows', '[AED|784|0.25|0.01|Up|100|No|02:02|No]');
        Observer.Expect('too many columns ok', 'Yes');
        Observer.Expect('too many columns rows', '[AED|784|0.25|0.01|Nearest|100|No|02:02|No]');
        Observer.Ignore('empty line between ok');
        Observer.Ignore('empty line between error');
        Observer.Ignore('empty line between code');
        Observer.Ignore('empty line between rows');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure DateFormula_EvaluateForms()
    var
        O: Codeunit "Probe Observer";
        Texts: List of [Text];
        T: Text;
        DF: DateFormula;
    begin
        Texts.Add('');
        Texts.Add('<>');
        Texts.Add('   ');
        Texts.Add('1D');
        Texts.Add('<1D>');
        Texts.Add('-1D');
        Texts.Add('+1D');
        Texts.Add('1D+1W');
        Texts.Add('1D1W');
        Texts.Add('CM');
        Texts.Add('cm');
        Texts.Add('1X');
        Texts.Add('D');
        Texts.Add('1');
        Texts.Add('WD1');
        Texts.Add('-WD1');
        Texts.Add('<1D');
        Texts.Add('1D>');
        Texts.Add('1Q');
        Texts.Add('1P');
        Texts.Add('1D1M1Y');
        Texts.Add('99999D');
        Texts.Add('1d');
        foreach T in Texts do begin
            Clear(DF);
            if Evaluate(DF, T) then
                O.Observe('evaluate_dateformula_[' + T + ']', 'ok:[' + Format(DF) + ']')
            else
                O.Observe('evaluate_dateformula_[' + T + ']', 'fail');
        end;
        O.Expect('evaluate_dateformula_[]', 'ok:[]');
        O.Expect('evaluate_dateformula_[<>]', 'ok:[]');
        O.Expect('evaluate_dateformula_[   ]', 'ok:[]');
        O.Expect('evaluate_dateformula_[1D]', 'ok:[1D]');
        O.Expect('evaluate_dateformula_[<1D>]', 'ok:[1D]');
        O.Expect('evaluate_dateformula_[-1D]', 'ok:[-1D]');
        O.Expect('evaluate_dateformula_[+1D]', 'ok:[+1D]');
        O.Expect('evaluate_dateformula_[1D+1W]', 'ok:[1D+1W]');
        O.Expect('evaluate_dateformula_[1D1W]', 'fail');
        O.Expect('evaluate_dateformula_[CM]', 'ok:[CM]');
        O.Expect('evaluate_dateformula_[cm]', 'ok:[CM]');
        O.Expect('evaluate_dateformula_[1X]', 'fail');
        O.Expect('evaluate_dateformula_[D]', 'fail');
        O.Expect('evaluate_dateformula_[1]', 'fail');
        O.Expect('evaluate_dateformula_[WD1]', 'ok:[WD1]');
        O.Expect('evaluate_dateformula_[-WD1]', 'ok:[-WD1]');
        O.Expect('evaluate_dateformula_[<1D]', 'ok:[1D]');
        O.Expect('evaluate_dateformula_[1D>]', 'ok:[1D]');
        O.Expect('evaluate_dateformula_[1Q]', 'ok:[1Q]');
        O.Expect('evaluate_dateformula_[1P]', 'fail');
        O.Expect('evaluate_dateformula_[1D1M1Y]', 'fail');
        O.Expect('evaluate_dateformula_[99999D]', 'fail');
        O.Expect('evaluate_dateformula_[1d]', 'ok:[1D]');
        O.Verify();
    end;

    [TryFunction]
    local procedure TryEvaluate(Formula: Text; Base: Date; var Result: Text)
    var
        DF: DateFormula;
    begin
        Evaluate(DF, Formula);
        Result := Format(CalcDate(DF, Base), 0, 9) + ' | formula text [' + Format(DF) + ']';
    end;

    local procedure Eval(Formula: Text): Text
    var
        Result: Text;
    begin
        if TryEvaluate(Formula, 20270315D, Result) then
            exit(Result);
        exit('ERR:' + CopyStr(GetLastErrorText(), 1, 120) + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure EvaluateDateFormula_Spaces()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('<CM+1D> (no spaces)', Eval('<CM+1D>'));
        Observer.Observe('<CM + 1D>', Eval('<CM + 1D>'));
        Observer.Observe('<CM+ 1D>', Eval('<CM+ 1D>'));
        Observer.Observe('< CM+1D >', Eval('< CM+1D >'));
        Observer.Observe('<CM +1D>', Eval('<CM +1D>'));
        Observer.Observe('<CM+1D > (trailing)', Eval('<CM+1D >'));
        Observer.Observe('< CM+1D> (leading)', Eval('< CM+1D>'));
        Observer.Observe('<1 D>', Eval('<1 D>'));
        Observer.Observe('<1D> with outer spaces', Eval(' <1D> '));
        Observer.Observe('CM + 1D without angle brackets', Eval('CM + 1D'));
        Observer.Observe('<CM - 1D>', Eval('<CM - 1D>'));
        Observer.Observe('<CM -1D>', Eval('<CM -1D>'));
        Observer.Observe('<CM- 1D>', Eval('<CM- 1D>'));
        Observer.Expect('<CM+1D> (no spaces)', '2027-04-01 | formula text [CM+1D]');
        Observer.Expect('<CM + 1D>', '2027-04-01 | formula text [CM+1D]');
        Observer.Expect('<CM+ 1D>', '2027-04-01 | formula text [CM+1D]');
        Observer.Expect('< CM+1D >', '2027-04-01 | formula text [CM+1D]');
        Observer.Expect('<CM +1D>', '2027-04-01 | formula text [CM+1D]');
        Observer.Expect('<CM+1D > (trailing)', '2027-04-01 | formula text [CM+1D]');
        Observer.Expect('< CM+1D> (leading)', '2027-04-01 | formula text [CM+1D]');
        Observer.Expect('<1 D>', '2027-03-16 | formula text [1D]');
        Observer.Expect('<1D> with outer spaces', '2027-03-16 | formula text [1D]');
        Observer.Expect('CM + 1D without angle brackets', '2027-04-01 | formula text [CM+1D]');
        Observer.Expect('<CM - 1D>', '2027-03-30 | formula text [CM-1D]');
        Observer.Expect('<CM -1D>', '2027-03-30 | formula text [CM-1D]');
        Observer.Expect('<CM- 1D>', '2027-03-30 | formula text [CM-1D]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEval(Text_: Text; var Row: Record "LT Y67 TF Row")
    begin
        Evaluate(Row.Filt, Text_);
    end;

    [Test]
    procedure TableFilterField_Evaluate_Forms()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT Y67 TF Row";
        V: Variant;
        Texts: List of [Text];
        T: Text;
        i: Integer;
    begin
        Texts.Add('LT Y67 TF Row: Id=1..5');
        Texts.Add('LT Y67 TF Row: Id=1..5,Note=a');
        Texts.Add('LT Y67 TF Row: Id=1..5|Note=a');
        Texts.Add('LT Y67 TF Row: Id=''1''');
        Texts.Add('Customer: No.=1');
        Texts.Add('Id=1..5');
        Texts.Add('');
        Texts.Add('LT Y67 TF Row: ');
        Texts.Add('LT Y67 TF Row: Unknown=1');
        foreach T in Texts do begin
            i += 1;
            Clear(Row);
            ClearLastError();
            if TryEval(T, Row) then
                Observer.Observe(Format(i) + ' [' + T + ']', 'ok [' + Format(Row.Filt) + ']|[' + Format(Row.Filt, 0, 9) + ']')
            else
                Observer.Observe(Format(i) + ' [' + T + ']', 'error ' + GetLastErrorText() + '|' + GetLastErrorCode());
        end;
        Clear(Row);
        Evaluate(Row.Filt, 'LT Y67 TF Row: Id=1..5');
        V := Row.Filt;
        Observer.Observe('variant', Format(V));
        Observer.Expect('1 [LT Y67 TF Row: Id=1..5]', 'ok [LT Y67 TF Row: Id=1..5]|[LT Y67 TF Row: Id=1..5]');
        Observer.Expect('2 [LT Y67 TF Row: Id=1..5,Note=a]', 'ok [LT Y67 TF Row: Id=1..5,Note=a]|[LT Y67 TF Row: Id=1..5,Note=a]');
        Observer.Expect('3 [LT Y67 TF Row: Id=1..5|Note=a]', 'error The value "LT Y67 TF Row: Id=1..5|Note=a" can''t be evaluated into type TableFilter. The value "Note" can''t be evaluated into type Integer.|Evaluate:InvalidFilterExpression');
        Observer.Expect('4 [LT Y67 TF Row: Id=''1'']', 'ok [LT Y67 TF Row: Id=1]|[LT Y67 TF Row: Id=1]');
        Observer.Expect('5 [Customer: No.=1]', 'ok [Customer: No.=1]|[Customer: No.=1]');
        Observer.Expect('6 [Id=1..5]', 'error The value "Id=1..5" can''t be evaluated into type TableFilter.|Evaluate');
        Observer.Expect('7 []', 'ok []|[]');
        Observer.Expect('8 [LT Y67 TF Row: ]', 'ok [LT Y67 TF Row: ]|[LT Y67 TF Row: ]');
        Observer.Expect('9 [LT Y67 TF Row: Unknown=1]', 'error The value "LT Y67 TF Row: Unknown=1" can''t be evaluated into type TableFilter. The supplied field number ''Unknown'' cannot be found in the ''LT Y67 TF Row'' table.|Evaluate:FieldNotFound');
        Observer.Expect('variant', 'LT Y67 TF Row: Id=1..5');
        Observer.Verify();
    end;
}
