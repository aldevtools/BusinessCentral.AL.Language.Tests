// Observe-only probes (writer A). Rows: Format milliseconds/standard numbers, Trim, text edge functions, DelChr,
// time zone of CreateDateTime, closing dates, Date2DWY, CalcDate, DateFormula Evaluate, Format strings, Option format.
codeunit 56909 "PA Text Date Format General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Try(Op: Integer; A: Text; B: Text; N1: Integer; N2: Integer): Text
    var
        R: Text;
    begin
        if TryF(Op, A, B, N1, N2, R) then
            exit('[' + R + ']');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryF(Op: Integer; A: Text; B: Text; N1: Integer; N2: Integer; var R: Text)
    var
        TB: TextBuilder;
        I: Integer;
    begin
        case Op of
            1:
                R := A.Substring(N1);
            2:
                R := A.Substring(N1, N2);
            3:
                R := DelStr(A, N1);
            4:
                R := DelStr(A, N1, N2);
            5:
                R := InsStr(A, B, N1);
            6:
                R := IncStr(A);
            7:
                R := ConvertStr(A, B, '12345678'.Substring(1, StrLen(B)));
            8:
                R := Format(A.IndexOf(B, N1));
            9:
                R := Format(A.LastIndexOf(B, N1));
            10:
                R := Format(A.LastIndexOf(B));
            11:
                begin
                    TB.Append(A);
                    TB.Insert(N1, B);
                    R := TB.ToText();
                end;
            12:
                begin
                    TB.Append(A);
                    TB.Remove(N1, N2);
                    R := TB.ToText();
                end;
            13:
                begin
                    TB.Append(A);
                    TB.Replace(B, '#');
                    R := TB.ToText();
                end;
            14:
                R := CopyStr(A, N1, N2);
            15:
                R := Format(StrPos(A, B));
            16:
                R := A.Substring(N1, N2);
            17:
                R := Format(A.Contains(B));
            18:
                R := Format(A.StartsWith(B));
            19:
                R := Format(A.EndsWith(B));
            20:
                R := A.PadLeft(N1, 'x').PadRight(N1 + 2, 'y');
        end;
    end;

    [Test]
    procedure Text_DelStrInsStr()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('delstr_pos0', Try(3, 'abcdef', '', 0, 0));
        O.Observe('delstr_pos0_len2', Try(4, 'abcdef', '', 0, 2));
        O.Observe('delstr_neg_pos', Try(4, 'abcdef', '', -2, 2));
        O.Observe('delstr_pos3_len_past_end', Try(4, 'abcdef', '', 3, 100));
        O.Observe('delstr_pos3_len_neg', Try(4, 'abcdef', '', 3, -1));
        O.Observe('delstr_pos_past_end', Try(4, 'abcdef', '', 9, 2));
        O.Observe('delstr_pos_len_plus_1', Try(4, 'abcdef', '', 7, 2));
        O.Observe('delstr_no_len', Try(3, 'abcdef', '', 3, 0));
        O.Observe('insstr_pos0', Try(5, 'abcdef', 'XY', 0, 0));
        O.Observe('insstr_neg', Try(5, 'abcdef', 'XY', -1, 0));
        O.Observe('insstr_pos1', Try(5, 'abcdef', 'XY', 1, 0));
        O.Observe('insstr_pos_len_plus_1', Try(5, 'abcdef', 'XY', 7, 0));
        O.Observe('insstr_pos_past_end', Try(5, 'abcdef', 'XY', 10, 0));
        O.Expect('delstr_pos0', 'ERR:The value of DELSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2048./OutsidePermittedRange');
        O.Expect('delstr_pos0_len2', 'ERR:The value of DELSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647./OutsidePermittedRange');
        O.Expect('delstr_neg_pos', 'ERR:The value of DELSTR parameter 2 is outside of the permitted range. The current value is: -2. The permitted range is: from 1 to 2,147,483,647./OutsidePermittedRange');
        O.Expect('delstr_pos3_len_past_end', '[ab]');
        O.Expect('delstr_pos3_len_neg', 'ERR:The value of DELSTR parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 0 to 2,147,483,647./OutsidePermittedRange');
        O.Expect('delstr_pos_past_end', '[abcdef]');
        O.Expect('delstr_pos_len_plus_1', '[abcdef]');
        O.Expect('delstr_no_len', '[ab]');
        O.Expect('insstr_pos0', 'ERR:The value of INSSTR parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647./OutsidePermittedRange');
        O.Expect('insstr_neg', 'ERR:The value of INSSTR parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2,147,483,647./OutsidePermittedRange');
        O.Expect('insstr_pos1', '[XYabcdef]');
        O.Expect('insstr_pos_len_plus_1', '[abcdefXY]');
        O.Expect('insstr_pos_past_end', '[abcdefXY]');
        O.Verify();
    end;

    [Test]
    procedure Text_IncStrAndConvertStr()
    var
        O: Codeunit "Probe Observer";
        Tx: Text;
    begin
        O.Observe('incstr_A1', Try(6, 'A1', '', 0, 0));
        O.Observe('incstr_A9', Try(6, 'A9', '', 0, 0));
        O.Observe('incstr_A99', Try(6, 'A99', '', 0, 0));
        O.Observe('incstr_A099', Try(6, 'A099', '', 0, 0));
        O.Observe('incstr_empty', Try(6, '', '', 0, 0));
        O.Observe('incstr_no_digits', Try(6, 'ABC', '', 0, 0));
        O.Observe('incstr_digits_then_text', Try(6, '12AB', '', 0, 0));
        O.Observe('incstr_9', Try(6, '9', '', 0, 0));
        O.Observe('incstr_with_increment_2', IncStrBy('A1', 2));
        O.Observe('incstr_with_increment_neg', IncStrBy('A5', -2));
        O.Observe('incstr_with_increment_zero', IncStrBy('A5', 0));
        O.Observe('convertstr_abc', Try(7, 'abc', 'ab', 0, 0));
        O.Observe('convertstr_empty_from', Try(7, 'abc', '', 0, 0));
        O.Expect('incstr_A1', '[A2]');
        O.Expect('incstr_A9', '[A10]');
        O.Expect('incstr_A99', '[A100]');
        O.Expect('incstr_A099', '[A100]');
        O.Expect('incstr_empty', '[]');
        O.Expect('incstr_no_digits', '[]');
        O.Expect('incstr_digits_then_text', '[13AB]');
        O.Expect('incstr_9', '[10]');
        O.Expect('incstr_with_increment_2', '[A3]');
        O.Expect('incstr_with_increment_neg', '[A3]');
        O.Expect('incstr_with_increment_zero', '[A5]');
        O.Expect('convertstr_abc', '[12c]');
        O.Expect('convertstr_empty_from', '[abc]');
        O.Verify();
    end;

    local procedure IncStrBy(T: Text; By: Integer): Text
    var
        R: Text;
    begin
        if TryIncBy(T, By, R) then
            exit('[' + R + ']');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryIncBy(T: Text; By: Integer; var R: Text)
    begin
        R := IncStr(T, By);
    end;





    [Test]
    procedure Text_TrimUnicodeWhiteSpace()
    var
        O: Codeunit "Probe Observer";
        Ws: Text;
        T: Text;
        i: Integer;
        Codes: List of [Integer];
        Cd: Integer;
    begin
        Codes.Add(9);
        Codes.Add(10);
        Codes.Add(11);
        Codes.Add(12);
        Codes.Add(13);
        Codes.Add(32);
        Codes.Add(133);
        Codes.Add(160);
        Codes.Add(5760);
        Codes.Add(8192);
        Codes.Add(8195);
        Codes.Add(8203);
        Codes.Add(8232);
        Codes.Add(8233);
        Codes.Add(8239);
        Codes.Add(12288);
        Codes.Add(65279);
        foreach Cd in Codes do begin
            Ws := '';
            Ws[1] := Cd;
            T := Ws + 'x' + Ws;
            O.Observe('trim_code_' + Format(Cd), Format(StrLen(T.Trim())) + ',' + Format(StrLen(T.TrimStart())) + ',' + Format(StrLen(T.TrimEnd())) + ' of ' + Format(StrLen(T)));
        end;
        O.Expect('trim_code_9', '1,2,2 of 3');
        O.Expect('trim_code_10', '1,2,2 of 3');
        O.Expect('trim_code_11', '1,2,2 of 3');
        O.Expect('trim_code_12', '1,2,2 of 3');
        O.Expect('trim_code_13', '1,2,2 of 3');
        O.Expect('trim_code_32', '1,2,2 of 3');
        O.Expect('trim_code_133', '1,2,2 of 3');
        O.Expect('trim_code_160', '1,2,2 of 3');
        O.Expect('trim_code_5760', '1,2,2 of 3');
        O.Expect('trim_code_8192', '1,2,2 of 3');
        O.Expect('trim_code_8195', '1,2,2 of 3');
        O.Expect('trim_code_8203', '3,3,3 of 3');
        O.Expect('trim_code_8232', '1,2,2 of 3');
        O.Expect('trim_code_8233', '1,2,2 of 3');
        O.Expect('trim_code_8239', '1,2,2 of 3');
        O.Expect('trim_code_12288', '1,2,2 of 3');
        O.Expect('trim_code_65279', '3,3,3 of 3');
        O.Verify();
    end;

    [Test]
    procedure Text_TrimWithCharacterSet()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('trimstart_xy', 'xxayyxbx'.TrimStart('xy'));
        O.Observe('trimend_xy', 'xxayyxbx'.TrimEnd('xy'));
        O.Observe('trimstart_set_case_sensitive', 'XxaxX'.TrimStart('x'));
        O.Observe('trimend_set_case_sensitive', 'XxaxX'.TrimEnd('x'));
        O.Observe('trimstart_empty_set', '  a  '.TrimStart(''));
        O.Observe('trimend_all_chars', 'xxx'.TrimEnd('x') + '|');
        O.Observe('trimstart_set_no_space', '  a  '.TrimStart('x'));
        O.Observe('trimstart_space_in_set', '  a  '.TrimStart(' '));
        O.Expect('trimstart_xy', 'ayyxbx');
        O.Expect('trimend_xy', 'xxayyxb');
        O.Expect('trimstart_set_case_sensitive', 'XxaxX');
        O.Expect('trimend_set_case_sensitive', 'XxaxX');
        O.Expect('trimstart_empty_set', 'a  ');
        O.Expect('trimend_all_chars', '|');
        O.Expect('trimstart_set_no_space', '  a  ');
        O.Expect('trimstart_space_in_set', 'a  ');
        O.Verify();
    end;

    [Test]
    procedure Text_DelChrForms()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('delchr_no_which', '[' + DelChr('  a b  ') + ']');
        O.Observe('delchr_which_empty_chars', '[' + DelChr('  a b  ', '=') + ']');
        O.Observe('delchr_lead', '[' + DelChr('  a b  ', '<') + ']');
        O.Observe('delchr_trail', '[' + DelChr('  a b  ', '>') + ']');
        O.Observe('delchr_all_spaces', '[' + DelChr('  a b  ', '=', ' ') + ']');
        O.Observe('delchr_both_x', '[' + DelChr('xxaxbxx', '<>', 'x') + ']');
        O.Observe('delchr_case', '[' + DelChr('XxaXx', '=', 'x') + ']');
        O.Observe('delchr_chars_no_which_char_arg', '[' + DelChr('  a b  ', '=', ' a') + ']');
        O.Expect('delchr_no_which', '[ab]');
        O.Expect('delchr_which_empty_chars', '[ab]');
        O.Expect('delchr_lead', '[a b  ]');
        O.Expect('delchr_trail', '[  a b]');
        O.Expect('delchr_all_spaces', '[ab]');
        O.Expect('delchr_both_x', '[axb]');
        O.Expect('delchr_case', '[XaX]');
        O.Expect('delchr_chars_no_which_char_arg', '[b]');
        O.Verify();
    end;
}
