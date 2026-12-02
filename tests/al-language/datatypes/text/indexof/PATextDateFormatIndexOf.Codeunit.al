// Observe-only probes (writer A). Rows: Format milliseconds/standard numbers, Trim, text edge functions, DelChr,
// time zone of CreateDateTime, closing dates, Date2DWY, CalcDate, DateFormula Evaluate, Format strings, Option format.
codeunit 56914 "PA Text Date Format IndexOf"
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
    procedure Text_IndexOfAndTextBuilderEdges()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('indexof_empty_start1', Try(8, 'abc', '', 1, 0));
        O.Observe('indexof_empty_start2', Try(8, 'abc', '', 2, 0));
        O.Observe('indexof_empty_start_len_plus_1', Try(8, 'abc', '', 4, 0));
        O.Observe('indexof_empty_start_0', Try(8, 'abc', '', 0, 0));
        O.Observe('indexof_b_start_0', Try(8, 'abc', 'b', 0, 0));
        O.Observe('indexof_b_start_5', Try(8, 'abc', 'b', 5, 0));
        O.Observe('indexof_b_start_neg', Try(8, 'abc', 'b', -1, 0));
        O.Observe('lastindexof_empty', Try(10, 'abc', '', 0, 0));
        O.Observe('lastindexof_empty_start3', Try(9, 'abc', '', 3, 0));
        O.Observe('lastindexof_b_start2', Try(9, 'abcb', 'b', 2, 0));
        O.Observe('lastindexof_b_start_0', Try(9, 'abcb', 'b', 0, 0));
        O.Observe('lastindexof_b_start_past_end', Try(9, 'abcb', 'b', 9, 0));
        O.Observe('lastindexof_b_start_neg', Try(9, 'abcb', 'b', -1, 0));
        O.Observe('textbuilder_insert_at_0', Try(11, 'abc', 'X', 0, 0));
        O.Observe('textbuilder_insert_at_len_plus_1', Try(11, 'abc', 'X', 4, 0));
        O.Observe('textbuilder_insert_at_len_plus_2', Try(11, 'abc', 'X', 5, 0));
        O.Observe('textbuilder_insert_at_1', Try(11, 'abc', 'X', 1, 0));
        O.Observe('textbuilder_remove_0_1', Try(12, 'abc', '', 0, 1));
        O.Observe('textbuilder_remove_1_5', Try(12, 'abc', '', 1, 5));
        O.Observe('textbuilder_remove_2_1', Try(12, 'abc', '', 2, 1));
        O.Observe('textbuilder_remove_4_1', Try(12, 'abc', '', 4, 1));
        O.Observe('textbuilder_replace_empty_old', Try(13, 'abc', '', 0, 0));
        O.Observe('textbuilder_replace_b', Try(13, 'abc', 'b', 0, 0));
        O.Observe('strpos_empty', Try(15, 'abc', '', 0, 0));
        O.Observe('contains_empty', Try(17, 'abc', '', 0, 0));
        O.Observe('startswith_empty', Try(18, 'abc', '', 0, 0));
        O.Observe('endswith_empty', Try(19, 'abc', '', 0, 0));
        O.Observe('padleft_n5', Try(20, 'ab', '', 5, 0));
        O.Observe('padleft_n1_shorter', Try(20, 'abcdef', '', 1, 0));
        O.Expect('indexof_empty_start1', '[1]');
        O.Expect('indexof_empty_start2', '[2]');
        O.Expect('indexof_empty_start_len_plus_1', '[4]');
        O.Expect('indexof_empty_start_0', 'ERR:Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')/ArgumentOutOfRange');
        O.Expect('indexof_b_start_0', 'ERR:Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')/ArgumentOutOfRange');
        O.Expect('indexof_b_start_5', 'ERR:Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')/ArgumentOutOfRange');
        O.Expect('indexof_b_start_neg', 'ERR:Index was out of range. Must be non-negative and less than or equal to the size of the collection. (Parameter ''startIndex'')/ArgumentOutOfRange');
        O.Expect('lastindexof_empty', '[4]');
        O.Expect('lastindexof_empty_start3', '[4]');
        O.Expect('lastindexof_b_start2', '[2]');
        O.Expect('lastindexof_b_start_0', 'ERR:Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')/ArgumentOutOfRange');
        O.Expect('lastindexof_b_start_past_end', 'ERR:Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')/ArgumentOutOfRange');
        O.Expect('lastindexof_b_start_neg', 'ERR:Index was out of range. Must be non-negative and less than the size of the collection. (Parameter ''startIndex'')/ArgumentOutOfRange');
        O.Expect('textbuilder_insert_at_0', 'ERR:An invalid argument was passed to a ''TextBuilder'' data type method./ArgumentOutOfRange');
        O.Expect('textbuilder_insert_at_len_plus_1', '[abcX]');
        O.Expect('textbuilder_insert_at_len_plus_2', 'ERR:An invalid argument was passed to a ''TextBuilder'' data type method./ArgumentOutOfRange');
        O.Expect('textbuilder_insert_at_1', '[Xabc]');
        O.Expect('textbuilder_remove_0_1', 'ERR:An invalid argument was passed to a ''TextBuilder'' data type method./ArgumentOutOfRange');
        O.Expect('textbuilder_remove_1_5', 'ERR:An invalid argument was passed to a ''TextBuilder'' data type method./ArgumentOutOfRange');
        O.Expect('textbuilder_remove_2_1', '[ac]');
        O.Expect('textbuilder_remove_4_1', 'ERR:An invalid argument was passed to a ''TextBuilder'' data type method./ArgumentOutOfRange');
        O.Expect('textbuilder_replace_empty_old', 'ERR:An invalid argument was passed to a ''TextBuilder'' data type method./Argument');
        O.Expect('textbuilder_replace_b', '[a#c]');
        O.Expect('strpos_empty', '[0]');
        O.Expect('contains_empty', '[Yes]');
        O.Expect('startswith_empty', '[Yes]');
        O.Expect('endswith_empty', '[Yes]');
        O.Expect('padleft_n5', '[xxxabyy]');
        O.Expect('padleft_n1_shorter', '[abcdef]');
        O.Verify();
    end;
}
