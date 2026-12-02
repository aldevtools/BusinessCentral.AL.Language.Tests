// Observe-only probes (writer A). Rows: Format milliseconds/standard numbers, Trim, text edge functions, DelChr,
// time zone of CreateDateTime, closing dates, Date2DWY, CalcDate, DateFormula Evaluate, Format strings, Option format.
codeunit 56913 "PA Text Date Format Substring"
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
    procedure Text_SubstringBounds()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('substring_0', Try(1, 'abcdef', '', 0, 0));
        O.Observe('substring_neg', Try(1, 'abcdef', '', -1, 0));
        O.Observe('substring_1', Try(1, 'abcdef', '', 1, 0));
        O.Observe('substring_len_plus_1', Try(1, 'abcdef', '', 7, 0));
        O.Observe('substring_len_plus_2', Try(1, 'abcdef', '', 8, 0));
        O.Observe('substring_2_neg_count', Try(2, 'abcdef', '', 2, -1));
        O.Observe('substring_2_zero_count', Try(2, 'abcdef', '', 2, 0));
        O.Observe('substring_2_past_end', Try(2, 'abcdef', '', 4, 10));
        O.Observe('substring_start0_count2', Try(2, 'abcdef', '', 0, 2));
        O.Observe('copystr_start0', Try(14, 'abcdef', '', 0, 2));
        O.Observe('copystr_start_past_end', Try(14, 'abcdef', '', 9, 2));
        O.Observe('copystr_neg_count', Try(14, 'abcdef', '', 2, -1));
        O.Expect('substring_0', 'ERR:startIndex (''-1'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -1./ArgumentOutOfRange');
        O.Expect('substring_neg', 'ERR:startIndex (''-2'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -2./ArgumentOutOfRange');
        O.Expect('substring_1', '[abcdef]');
        O.Expect('substring_len_plus_1', '[]');
        O.Expect('substring_len_plus_2', 'ERR:startIndex cannot be larger than length of string. (Parameter ''startIndex'')/ArgumentOutOfRange');
        O.Expect('substring_2_neg_count', 'ERR:length (''-1'') must be a non-negative value. (Parameter ''length'')\Actual value was -1./ArgumentOutOfRange');
        O.Expect('substring_2_zero_count', '[]');
        O.Expect('substring_2_past_end', '[def]');
        O.Expect('substring_start0_count2', 'ERR:startIndex (''-1'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -1./ArgumentOutOfRange');
        O.Expect('copystr_start0', 'ERR:The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647./OutsidePermittedRange');
        O.Expect('copystr_start_past_end', '[]');
        O.Expect('copystr_neg_count', 'ERR:The value of COPYSTR parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 0 to 2,147,483,647./OutsidePermittedRange');
        O.Verify();
    end;
}
