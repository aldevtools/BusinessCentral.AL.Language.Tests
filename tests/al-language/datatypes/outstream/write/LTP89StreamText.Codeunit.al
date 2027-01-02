// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/outstream/outstream-write-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT P89 Rec (74625), LT P89 Helper (74627), Temp Blob (System Application)
// Probe: written against BC 29 (observation only; facts are measured later). P89
// Probe (aldevtools/BusinessCentral.AL.Runner#11695): the tests from OutStream_WriteTextLength_Utf8_Ascii_WritesWholeText on, Write(Value, Length) on
//   every stream encoding: texts (ASCII, 2 and 3 bytes, surrogate pair and half of one, zero characters, line break, characters outside the code page,
//   empty, 5000 characters), lengths (negative, 0, inside, equal, beyond), argument kinds, result used or not, writes in a row, kinds of streams, and
//   values of a fixed size. A result reads '<return value>/<number of bytes>:<bytes>'.
// Measured locally on 28.5.54976.60507; 27.5 and 29.0 by CI.
// Already pinned elsewhere: Write(Text, Length) on a default stream (Text_WriteWithLength below, P102WriteTextLike.al, StreamLengthOthers.al);
//   one text on a UTF-8 stream (JsonReadFromZeroBytes.al); WriteText(Text, Length) (P130WriteText.al).
// The tests from OutStream_WriteChar_Utf8_WithAndWithoutLength on (same issue): a Char on every encoding, with a Length and without one, and in a Variant.
// A stream on a File: codeunit "LT P110 File Streams" (on-premises app). The streams of two report events: "LT P89 Stream Events".
// The last tests (review of corpus #2817): a Text and a Code field of a record as the argument, and the lengths 0, -1 and 2147483647 for values of a fixed size.
// Not measured: Record and RecordId.
// BC versions: 29 (the tests for #11695: 27, 28, 29)

codeunit 74646 "LT P89 Stream Text"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure DumpText(V: Text): Text
    var
        Rec: Record "LT P89 Rec";
        Helper: Codeunit "LT P89 Helper";
        Out: OutStream;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.Write(V);
        Rec.Modify();
        exit(Helper.Dump(Rec));
    end;

    local procedure DumpText10(V: Text[10]): Text
    var
        Rec: Record "LT P89 Rec";
        Helper: Codeunit "LT P89 Helper";
        Out: OutStream;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.Write(V);
        Rec.Modify();
        exit(Helper.Dump(Rec));
    end;

    local procedure DumpCode(V: Code[10]): Text
    var
        Rec: Record "LT P89 Rec";
        Helper: Codeunit "LT P89 Helper";
        Out: OutStream;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.Write(V);
        Rec.Modify();
        exit(Helper.Dump(Rec));
    end;

    [TryFunction]
    local procedure TryWriteLen(var Out: OutStream; V: Text; Len: Integer)
    begin
        Out.Write(V, Len);
    end;

    [TryFunction]
    local procedure TryReadText(var Ins: InStream; var V: Text; var N: Integer)
    begin
        N := Ins.Read(V);
    end;

    [TryFunction]
    local procedure TryReadTextLen(var Ins: InStream; var V: Text; Len: Integer; var N: Integer)
    begin
        N := Ins.Read(V, Len);
    end;

    [TryFunction]
    local procedure TryReadText10(var Ins: InStream; var V: Text[10]; var N: Integer)
    begin
        N := Ins.Read(V);
    end;

    [TryFunction]
    local procedure TryReadCode(var Ins: InStream; var V: Code[10]; var N: Integer)
    begin
        N := Ins.Read(V);
    end;

    local procedure ReadText(var Ins: InStream; var V: Text): Text
    var
        N: Integer;
    begin
        if TryReadText(Ins, V, N) then
            exit('ok n=' + Format(N));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ReadTextLen(var Ins: InStream; var V: Text; Len: Integer): Text
    var
        N: Integer;
    begin
        if TryReadTextLen(Ins, V, Len, N) then
            exit('ok n=' + Format(N));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ReadText10(var Ins: InStream; var V: Text[10]): Text
    var
        N: Integer;
    begin
        if TryReadText10(Ins, V, N) then
            exit('ok n=' + Format(N));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ReadCode(var Ins: InStream; var V: Code[10]): Text
    var
        N: Integer;
    begin
        if TryReadCode(Ins, V, N) then
            exit('ok n=' + Format(N));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure Text_BytesWritten()
    var
        Observer: Codeunit "Probe Observer";
        Wide: Text;
    begin
        Observer.Observe('empty', DumpText(''));
        Observer.Observe('a', DumpText('a'));
        Observer.Observe('abc', DumpText('abc'));
        Observer.Observe('spaces', DumpText('  '));
        Observer.Observe('umlaut', DumpText('äöü'));
        Wide[1] := 8364;
        Observer.Observe('euro', DumpText(Wide));
        Wide[1] := 0;
        Observer.Observe('nul_char', DumpText(Wide));
        Observer.Observe('nul_between', DumpText('a' + Format(Wide) + 'b'));
        Observer.Observe('text10_abc', DumpText10('abc'));
        Observer.Observe('text10_empty', DumpText10(''));
        Observer.Observe('code_abc', DumpCode('abc'));
        Observer.Observe('code_empty', DumpCode(''));
        Observer.Expect('empty', '1:00');
        Observer.Expect('a', '2:6100');
        Observer.Expect('abc', '4:61626300');
        Observer.Expect('spaces', '3:202000');
        Observer.Expect('umlaut', '4:84948100');
        Observer.Expect('euro', '2:B100');
        Observer.Expect('nul_char', '1:00');
        Observer.Expect('nul_between', '3:616200');
        Observer.Expect('text10_abc', '4:61626300');
        Observer.Expect('text10_empty', '1:00');
        Observer.Expect('code_abc', '4:41424300');
        Observer.Expect('code_empty', '1:00');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WriteWithLength()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P89 Rec";
        Helper: Codeunit "LT P89 Helper";
        Out: OutStream;
        Lens: List of [Integer];
        Len: Integer;
        Res: Text;
    begin
        Lens.Add(0);
        Lens.Add(1);
        Lens.Add(3);
        Lens.Add(5);
        Lens.Add(10);
        Lens.Add(-1);
        foreach Len in Lens do begin
            Helper.Fresh(Rec);
            Rec.Data.CreateOutStream(Out);
            if TryWriteLen(Out, 'abcde', Len) then
                Res := 'ok'
            else
                Res := 'error:' + GetLastErrorText() + '|' + GetLastErrorCode();
            Rec.Modify();
            Observer.Observe('len' + Format(Len), Res);
            Observer.Observe('len' + Format(Len) + '_bytes', Helper.Dump(Rec));
        end;
        Observer.Expect('len0', 'ok');
        Observer.Expect('len0_bytes', '1:00');
        Observer.Expect('len1', 'ok');
        Observer.Expect('len1_bytes', '2:6100');
        Observer.Expect('len3', 'ok');
        Observer.Expect('len3_bytes', '4:61626300');
        Observer.Expect('len5', 'ok');
        Observer.Expect('len5_bytes', '6:616263646500');
        Observer.Expect('len10', 'ok');
        Observer.Expect('len10_bytes', '6:616263646500');
        Observer.Expect('len-1', 'ok');
        Observer.Expect('len-1_bytes', '6:616263646500');
        Observer.Verify();
    end;

    [Test]
    procedure Text_RoundTrip_PastEnd()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P89 Rec";
        Helper: Codeunit "LT P89 Helper";
        Out: OutStream;
        Ins: InStream;
        EmptyIns: InStream;
        R: Text;
        R2: Text;
        R3: Text;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.Write('abc');
        Out.Write('de');
        Rec.Modify();
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(Ins);
        Observer.Observe('length', Format(Rec.Data.Length()));
        Observer.Observe('read1', ReadText(Ins, R));
        Observer.Observe('value1', R);
        Observer.Observe('eos_after1', Format(Ins.EOS()));
        Observer.Observe('read2', ReadText(Ins, R2));
        Observer.Observe('value2', R2);
        Observer.Observe('read_past_end', ReadText(Ins, R3));
        Observer.Observe('value_past_end', R3);
        Helper.Fresh(Rec);
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(EmptyIns);
        Observer.Observe('empty_eos', Format(EmptyIns.EOS()));
        Observer.Observe('read_empty', ReadText(EmptyIns, R3));
        Observer.Observe('value_empty', R3);
        Observer.Expect('length', '7');
        Observer.Expect('read1', 'ok n=4');
        Observer.Expect('value1', 'abc');
        Observer.Expect('eos_after1', 'No');
        Observer.Expect('read2', 'ok n=3');
        Observer.Expect('value2', 'de');
        Observer.Expect('read_past_end', 'ok n=0');
        Observer.Expect('value_past_end', '');
        Observer.Expect('empty_eos', 'Yes');
        Observer.Expect('read_empty', 'ok n=0');
        Observer.Expect('value_empty', '');
        Observer.Verify();
    end;

    [Test]
    procedure Text_ReadWithLength()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P89 Rec";
        Helper: Codeunit "LT P89 Helper";
        Out: OutStream;
        Ins: InStream;
        R: Text;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.Write('abcdefgh');
        Rec.Modify();
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(Ins);
        Observer.Observe('read_len3', ReadTextLen(Ins, R, 3));
        Observer.Observe('value_len3', R);
        Observer.Observe('pos_after_len3', Format(Ins.Position()));
        Observer.Observe('read_len0', ReadTextLen(Ins, R, 0));
        Observer.Observe('value_len0', R);
        Observer.Observe('read_len2', ReadTextLen(Ins, R, 2));
        Observer.Observe('value_len2', R);
        Observer.Observe('read_len100', ReadTextLen(Ins, R, 100));
        Observer.Observe('value_len100', R);
        Observer.Observe('eos', Format(Ins.EOS()));
        Observer.Observe('read_len1_past_end', ReadTextLen(Ins, R, 1));
        Observer.Observe('value_len1_past_end', R);
        Observer.Observe('read_len_minus1', ReadTextLen(Ins, R, -1));
        Observer.Expect('read_len3', 'ok n=3');
        Observer.Expect('value_len3', 'abc');
        Observer.Expect('pos_after_len3', '4');
        Observer.Expect('read_len0', 'ok n=0');
        Observer.Expect('value_len0', '');
        Observer.Expect('read_len2', 'ok n=2');
        Observer.Expect('value_len2', 'de');
        Observer.Expect('read_len100', 'ok n=4');
        Observer.Expect('value_len100', 'fgh');
        Observer.Expect('eos', 'Yes');
        Observer.Expect('read_len1_past_end', 'ok n=0');
        Observer.Expect('value_len1_past_end', '');
        Observer.Expect('read_len_minus1', 'ok n=0');
        Observer.Verify();
    end;

    [Test]
    procedure Text_ReadIntoBoundedTypes()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P89 Rec";
        Helper: Codeunit "LT P89 Helper";
        Out: OutStream;
        Ins: InStream;
        T10: Text[10];
        C10: Code[10];
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.Write('abcdefghijklmnop');
        Rec.Modify();
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(Ins);
        Observer.Observe('read_text10', ReadText10(Ins, T10));
        Observer.Observe('value_text10', T10);
        Rec.Data.CreateInStream(Ins);
        Observer.Observe('read_code10', ReadCode(Ins, C10));
        Observer.Observe('value_code10', C10);
        Observer.Expect('read_text10', 'ok n=10');
        Observer.Expect('value_text10', 'abcdefghij');
        Observer.Expect('read_code10', 'ok n=10');
        Observer.Expect('value_code10', 'ABCDEFGHIJ');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WriteText_VsWrite()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P89 Rec";
        Helper: Codeunit "LT P89 Helper";
        Out: OutStream;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('abc');
        Rec.Modify();
        Observer.Observe('writetext', Helper.Dump(Rec));
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.Write('abc');
        Rec.Modify();
        Observer.Observe('write', Helper.Dump(Rec));
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('abc');
        Out.WriteText();
        Rec.Modify();
        Observer.Observe('writetext_then_newline', Helper.Dump(Rec));
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('');
        Rec.Modify();
        Observer.Observe('writetext_empty', Helper.Dump(Rec));
        Observer.Expect('writetext', '3:616263');
        Observer.Expect('write', '4:61626300');
        Observer.Expect('writetext_then_newline', '5:6162630D0A');
        Observer.Expect('writetext_empty', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_Utf8_Ascii_WritesWholeText()
    // CLAIM: Write(Text, Length) on a UTF-8 stream writes the whole text and one zero byte, for every Length.
    begin
        Initialize();
        EachLength('abcde', TextEncoding::UTF8);
        Checks.Expect('len_-1', '6/6:616263646500');
        Checks.Expect('len_0', '6/6:616263646500');
        Checks.Expect('len_1', '6/6:616263646500');
        Checks.Expect('len_2', '6/6:616263646500');
        Checks.Expect('len_3', '6/6:616263646500');
        Checks.Expect('len_4', '6/6:616263646500');
        Checks.Expect('len_5', '6/6:616263646500');
        Checks.Expect('len_6', '6/6:616263646500');
        Checks.Expect('len_2147483647', '6/6:616263646500');
        Checks.Expect('len_-2147483647', '6/6:616263646500');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_Utf16_Ascii_WritesWholeText()
    // CLAIM: Write(Text, Length) on a UTF-16 stream writes the whole text and two zero bytes, for every Length.
    begin
        Initialize();
        EachLength('abcde', TextEncoding::UTF16);
        Checks.Expect('len_-1', '12/12:610062006300640065000000');
        Checks.Expect('len_0', '12/12:610062006300640065000000');
        Checks.Expect('len_1', '12/12:610062006300640065000000');
        Checks.Expect('len_2', '12/12:610062006300640065000000');
        Checks.Expect('len_3', '12/12:610062006300640065000000');
        Checks.Expect('len_4', '12/12:610062006300640065000000');
        Checks.Expect('len_5', '12/12:610062006300640065000000');
        Checks.Expect('len_6', '12/12:610062006300640065000000');
        Checks.Expect('len_2147483647', '12/12:610062006300640065000000');
        Checks.Expect('len_-2147483647', '12/12:610062006300640065000000');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_Windows_Ascii_CutsAtLength()
    // CLAIM: Write(Text, Length) on a Windows stream writes the first Length characters and one zero byte: none for 0, the whole text for a negative Length and one beyond the text.
    begin
        Initialize();
        EachLength('abcde', TextEncoding::Windows);
        Checks.Expect('len_-1', '6/6:616263646500');
        Checks.Expect('len_0', '1/1:00');
        Checks.Expect('len_1', '2/2:6100');
        Checks.Expect('len_2', '3/3:616200');
        Checks.Expect('len_3', '4/4:61626300');
        Checks.Expect('len_4', '5/5:6162636400');
        Checks.Expect('len_5', '6/6:616263646500');
        Checks.Expect('len_6', '6/6:616263646500');
        Checks.Expect('len_2147483647', '6/6:616263646500');
        Checks.Expect('len_-2147483647', '6/6:616263646500');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_MsDos_Ascii_CutsAtLength()
    // CLAIM: Write(Text, Length) on an MS-DOS stream writes the first Length characters and one zero byte: none for 0, the whole text for a negative Length and one beyond the text.
    begin
        Initialize();
        EachLength('abcde', TextEncoding::MSDos);
        Checks.Expect('len_-1', '6/6:616263646500');
        Checks.Expect('len_0', '1/1:00');
        Checks.Expect('len_1', '2/2:6100');
        Checks.Expect('len_2', '3/3:616200');
        Checks.Expect('len_3', '4/4:61626300');
        Checks.Expect('len_4', '5/5:6162636400');
        Checks.Expect('len_5', '6/6:616263646500');
        Checks.Expect('len_6', '6/6:616263646500');
        Checks.Expect('len_2147483647', '6/6:616263646500');
        Checks.Expect('len_-2147483647', '6/6:616263646500');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_Utf8_NonAscii_WritesWholeText()
    // CLAIM: characters of 2 and 3 bytes on a UTF-8 stream are all written, for every Length.
    begin
        Initialize();
        EachLength('aé€b', TextEncoding::UTF8);
        Checks.Expect('len_-1', '8/8:61C3A9E282AC6200');
        Checks.Expect('len_0', '8/8:61C3A9E282AC6200');
        Checks.Expect('len_1', '8/8:61C3A9E282AC6200');
        Checks.Expect('len_2', '8/8:61C3A9E282AC6200');
        Checks.Expect('len_3', '8/8:61C3A9E282AC6200');
        Checks.Expect('len_4', '8/8:61C3A9E282AC6200');
        Checks.Expect('len_5', '8/8:61C3A9E282AC6200');
        Checks.Expect('len_6', '8/8:61C3A9E282AC6200');
        Checks.Expect('len_2147483647', '8/8:61C3A9E282AC6200');
        Checks.Expect('len_-2147483647', '8/8:61C3A9E282AC6200');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_Utf16_NonAscii_WritesWholeText()
    // CLAIM: non-ASCII characters on a UTF-16 stream are all written, for every Length.
    begin
        Initialize();
        EachLength('aé€b', TextEncoding::UTF16);
        Checks.Expect('len_-1', '10/10:6100E900AC2062000000');
        Checks.Expect('len_0', '10/10:6100E900AC2062000000');
        Checks.Expect('len_1', '10/10:6100E900AC2062000000');
        Checks.Expect('len_2', '10/10:6100E900AC2062000000');
        Checks.Expect('len_3', '10/10:6100E900AC2062000000');
        Checks.Expect('len_4', '10/10:6100E900AC2062000000');
        Checks.Expect('len_5', '10/10:6100E900AC2062000000');
        Checks.Expect('len_6', '10/10:6100E900AC2062000000');
        Checks.Expect('len_2147483647', '10/10:6100E900AC2062000000');
        Checks.Expect('len_-2147483647', '10/10:6100E900AC2062000000');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_Windows_NonAscii_CutsAtLength()
    // CLAIM: the Length counts characters on a Windows stream with non-ASCII text as well, one byte each.
    begin
        Initialize();
        EachLength('aé€b', TextEncoding::Windows);
        Checks.Expect('len_-1', '5/5:61E9806200');
        Checks.Expect('len_0', '1/1:00');
        Checks.Expect('len_1', '2/2:6100');
        Checks.Expect('len_2', '3/3:61E900');
        Checks.Expect('len_3', '4/4:61E98000');
        Checks.Expect('len_4', '5/5:61E9806200');
        Checks.Expect('len_5', '5/5:61E9806200');
        Checks.Expect('len_6', '5/5:61E9806200');
        Checks.Expect('len_2147483647', '5/5:61E9806200');
        Checks.Expect('len_-2147483647', '5/5:61E9806200');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_MsDos_NonAscii_CutsAtLength()
    // CLAIM: the Length counts characters on an MS-DOS stream with non-ASCII text as well, one byte each.
    begin
        Initialize();
        EachLength('aé€b', TextEncoding::MSDos);
        Checks.Expect('len_-1', '5/5:6182B16200');
        Checks.Expect('len_0', '1/1:00');
        Checks.Expect('len_1', '2/2:6100');
        Checks.Expect('len_2', '3/3:618200');
        Checks.Expect('len_3', '4/4:6182B100');
        Checks.Expect('len_4', '5/5:6182B16200');
        Checks.Expect('len_5', '5/5:6182B16200');
        Checks.Expect('len_6', '5/5:6182B16200');
        Checks.Expect('len_2147483647', '5/5:6182B16200');
        Checks.Expect('len_-2147483647', '5/5:6182B16200');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_EmptyText_WritesOnlyTerminator()
    // CLAIM: an empty text with a Length writes only the terminator: two zero bytes on a UTF-16 stream, one elsewhere.
    begin
        Initialize();
        EachEncoding('empty', '', 0);
        EachEncoding('empty', '', 1);
        EachEncoding('empty', '', -1);
        Checks.Expect('empty_utf8_0', '1/1:00');
        Checks.Expect('empty_utf16_0', '2/2:0000');
        Checks.Expect('empty_windows_0', '1/1:00');
        Checks.Expect('empty_msdos_0', '1/1:00');
        Checks.Expect('empty_default_0', '1/1:00');
        Checks.Expect('empty_utf8_1', '1/1:00');
        Checks.Expect('empty_utf16_1', '2/2:0000');
        Checks.Expect('empty_windows_1', '1/1:00');
        Checks.Expect('empty_msdos_1', '1/1:00');
        Checks.Expect('empty_default_1', '1/1:00');
        Checks.Expect('empty_utf8_-1', '1/1:00');
        Checks.Expect('empty_utf16_-1', '2/2:0000');
        Checks.Expect('empty_windows_-1', '1/1:00');
        Checks.Expect('empty_msdos_-1', '1/1:00');
        Checks.Expect('empty_default_-1', '1/1:00');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_SurrogatePair_Unicode_WritesWholeText()
    // CLAIM: a character of two UTF-16 units is written whole on a UTF-8 and a UTF-16 stream, also with a Length between its halves.
    var
        Len: Integer;
    begin
        Initialize();
        for Len := 0 to 5 do begin
            WriteWithLength('utf8', SurrogatePair(), Len, TextEncoding::UTF8);
            WriteWithLength('utf16', SurrogatePair(), Len, TextEncoding::UTF16);
        end;
        Checks.Expect('utf8_0', '7/7:61F09F98806200');
        Checks.Expect('utf16_0', '10/10:61003DD800DE62000000');
        Checks.Expect('utf8_1', '7/7:61F09F98806200');
        Checks.Expect('utf16_1', '10/10:61003DD800DE62000000');
        Checks.Expect('utf8_2', '7/7:61F09F98806200');
        Checks.Expect('utf16_2', '10/10:61003DD800DE62000000');
        Checks.Expect('utf8_3', '7/7:61F09F98806200');
        Checks.Expect('utf16_3', '10/10:61003DD800DE62000000');
        Checks.Expect('utf8_4', '7/7:61F09F98806200');
        Checks.Expect('utf16_4', '10/10:61003DD800DE62000000');
        Checks.Expect('utf8_5', '7/7:61F09F98806200');
        Checks.Expect('utf16_5', '10/10:61003DD800DE62000000');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_SurrogatePair_CodePages_CutsBetweenHalves()
    // CLAIM: on a Windows, an MS-DOS and a default stream the Length counts UTF-16 units: a character of two units is two question marks, and one when the Length ends between its halves.
    var
        Len: Integer;
    begin
        Initialize();
        for Len := 0 to 5 do begin
            WriteWithLength('windows', SurrogatePair(), Len, TextEncoding::Windows);
            WriteWithLength('msdos', SurrogatePair(), Len, TextEncoding::MSDos);
            WriteWithLengthDefault('default', SurrogatePair(), Len);
        end;
        WriteAll('pair', SurrogatePair());
        Checks.Expect('windows_0', '1/1:00');
        Checks.Expect('msdos_0', '1/1:00');
        Checks.Expect('default_0', '1/1:00');
        Checks.Expect('windows_1', '2/2:6100');
        Checks.Expect('msdos_1', '2/2:6100');
        Checks.Expect('default_1', '2/2:6100');
        Checks.Expect('windows_2', '3/3:613F00');
        Checks.Expect('msdos_2', '3/3:613F00');
        Checks.Expect('default_2', '3/3:613F00');
        Checks.Expect('windows_3', '4/4:613F3F00');
        Checks.Expect('msdos_3', '4/4:613F3F00');
        Checks.Expect('default_3', '4/4:613F3F00');
        Checks.Expect('windows_4', '5/5:613F3F6200');
        Checks.Expect('msdos_4', '5/5:613F3F6200');
        Checks.Expect('default_4', '5/5:613F3F6200');
        Checks.Expect('windows_5', '5/5:613F3F6200');
        Checks.Expect('msdos_5', '5/5:613F3F6200');
        Checks.Expect('default_5', '5/5:613F3F6200');
        Checks.Expect('pair_utf8_nolength', '7/7:61F09F98806200');
        Checks.Expect('pair_utf16_nolength', '10/10:61003DD800DE62000000');
        Checks.Expect('pair_windows_nolength', '5/5:613F3F6200');
        Checks.Expect('pair_msdos_nolength', '5/5:613F3F6200');
        Checks.Expect('pair_default_nolength', '5/5:613F3F6200');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_LoneSurrogate_WritesReplacement()
    // CLAIM: half of a surrogate pair is written as U+FFFD on a UTF-8 and a UTF-16 stream and as a question mark elsewhere, with a Length as without one.
    var
        V: Text;
    begin
        Initialize();
        V := 'abc';
        V[2] := 55357;
        WriteAll('lone', V);
        EachEncoding('lone', V, 1);
        EachEncoding('lone', V, 2);
        EachEncoding('lone', V, 3);
        Checks.Expect('lone_utf8_nolength', '6/6:61EFBFBD6300');
        Checks.Expect('lone_utf16_nolength', '8/8:6100FDFF63000000');
        Checks.Expect('lone_windows_nolength', '4/4:613F6300');
        Checks.Expect('lone_msdos_nolength', '4/4:613F6300');
        Checks.Expect('lone_default_nolength', '4/4:613F6300');
        Checks.Expect('lone_utf8_1', '6/6:61EFBFBD6300');
        Checks.Expect('lone_utf16_1', '8/8:6100FDFF63000000');
        Checks.Expect('lone_windows_1', '2/2:6100');
        Checks.Expect('lone_msdos_1', '2/2:6100');
        Checks.Expect('lone_default_1', '2/2:6100');
        Checks.Expect('lone_utf8_2', '6/6:61EFBFBD6300');
        Checks.Expect('lone_utf16_2', '8/8:6100FDFF63000000');
        Checks.Expect('lone_windows_2', '3/3:613F00');
        Checks.Expect('lone_msdos_2', '3/3:613F00');
        Checks.Expect('lone_default_2', '3/3:613F00');
        Checks.Expect('lone_utf8_3', '6/6:61EFBFBD6300');
        Checks.Expect('lone_utf16_3', '8/8:6100FDFF63000000');
        Checks.Expect('lone_windows_3', '4/4:613F6300');
        Checks.Expect('lone_msdos_3', '4/4:613F6300');
        Checks.Expect('lone_default_3', '4/4:613F6300');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_NulCharacter_WritesTextBeforeIt()
    // CLAIM: a zero character set into a text ends it (StrLen 1), and a write with a Length writes what stands before it.
    var
        V: Text;
        Len: Integer;
    begin
        Initialize();
        V := 'abcd';
        V[2] := 0;
        Checks.Observe('strlen', Format(StrLen(V)));
        for Len := 1 to 4 do
            EachEncoding('nul', V, Len);
        EachEncoding('nul', V, -1);
        Checks.Expect('strlen', '1');
        Checks.Expect('nul_utf8_1', '2/2:6100');
        Checks.Expect('nul_utf16_1', '4/4:61000000');
        Checks.Expect('nul_windows_1', '2/2:6100');
        Checks.Expect('nul_msdos_1', '2/2:6100');
        Checks.Expect('nul_default_1', '2/2:6100');
        Checks.Expect('nul_utf8_2', '2/2:6100');
        Checks.Expect('nul_utf16_2', '4/4:61000000');
        Checks.Expect('nul_windows_2', '2/2:6100');
        Checks.Expect('nul_msdos_2', '2/2:6100');
        Checks.Expect('nul_default_2', '2/2:6100');
        Checks.Expect('nul_utf8_3', '2/2:6100');
        Checks.Expect('nul_utf16_3', '4/4:61000000');
        Checks.Expect('nul_windows_3', '2/2:6100');
        Checks.Expect('nul_msdos_3', '2/2:6100');
        Checks.Expect('nul_default_3', '2/2:6100');
        Checks.Expect('nul_utf8_4', '2/2:6100');
        Checks.Expect('nul_utf16_4', '4/4:61000000');
        Checks.Expect('nul_windows_4', '2/2:6100');
        Checks.Expect('nul_msdos_4', '2/2:6100');
        Checks.Expect('nul_default_4', '2/2:6100');
        Checks.Expect('nul_utf8_-1', '2/2:6100');
        Checks.Expect('nul_utf16_-1', '4/4:61000000');
        Checks.Expect('nul_windows_-1', '2/2:6100');
        Checks.Expect('nul_msdos_-1', '2/2:6100');
        Checks.Expect('nul_default_-1', '2/2:6100');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_ZeroCharacterInside_Unicode_WritesWholeText()
    // CLAIM: zero characters inside a text are written like any other character on a UTF-8 and a UTF-16 stream, for every Length.
    var
        Len: Integer;
    begin
        Initialize();
        Checks.Observe('strlen', Format(StrLen(ZeroInside())));
        for Len := -1 to 7 do begin
            WriteWithLength('zero_utf8', ZeroInside(), Len, TextEncoding::UTF8);
            WriteWithLength('zero_utf16', ZeroInside(), Len, TextEncoding::UTF16);
        end;
        Checks.Expect('strlen', '6');
        Checks.Expect('zero_utf8_-1', '7/7:61620000636400');
        Checks.Expect('zero_utf16_-1', '14/14:6100620000000000630064000000');
        Checks.Expect('zero_utf8_0', '7/7:61620000636400');
        Checks.Expect('zero_utf16_0', '14/14:6100620000000000630064000000');
        Checks.Expect('zero_utf8_1', '7/7:61620000636400');
        Checks.Expect('zero_utf16_1', '14/14:6100620000000000630064000000');
        Checks.Expect('zero_utf8_2', '7/7:61620000636400');
        Checks.Expect('zero_utf16_2', '14/14:6100620000000000630064000000');
        Checks.Expect('zero_utf8_3', '7/7:61620000636400');
        Checks.Expect('zero_utf16_3', '14/14:6100620000000000630064000000');
        Checks.Expect('zero_utf8_4', '7/7:61620000636400');
        Checks.Expect('zero_utf16_4', '14/14:6100620000000000630064000000');
        Checks.Expect('zero_utf8_5', '7/7:61620000636400');
        Checks.Expect('zero_utf16_5', '14/14:6100620000000000630064000000');
        Checks.Expect('zero_utf8_6', '7/7:61620000636400');
        Checks.Expect('zero_utf16_6', '14/14:6100620000000000630064000000');
        Checks.Expect('zero_utf8_7', '7/7:61620000636400');
        Checks.Expect('zero_utf16_7', '14/14:6100620000000000630064000000');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_ZeroCharacterInside_CodePages_CutsAtLength()
    // CLAIM: zero characters inside a text are written and counted like any other character on a Windows, an MS-DOS and a default stream.
    var
        Len: Integer;
    begin
        Initialize();
        for Len := -1 to 7 do begin
            WriteWithLength('zero_windows', ZeroInside(), Len, TextEncoding::Windows);
            WriteWithLength('zero_msdos', ZeroInside(), Len, TextEncoding::MSDos);
            WriteWithLengthDefault('zero_default', ZeroInside(), Len);
        end;
        Checks.Expect('zero_windows_-1', '7/7:61620000636400');
        Checks.Expect('zero_msdos_-1', '7/7:61620000636400');
        Checks.Expect('zero_default_-1', '7/7:61620000636400');
        Checks.Expect('zero_windows_0', '1/1:00');
        Checks.Expect('zero_msdos_0', '1/1:00');
        Checks.Expect('zero_default_0', '1/1:00');
        Checks.Expect('zero_windows_1', '2/2:6100');
        Checks.Expect('zero_msdos_1', '2/2:6100');
        Checks.Expect('zero_default_1', '2/2:6100');
        Checks.Expect('zero_windows_2', '3/3:616200');
        Checks.Expect('zero_msdos_2', '3/3:616200');
        Checks.Expect('zero_default_2', '3/3:616200');
        Checks.Expect('zero_windows_3', '4/4:61620000');
        Checks.Expect('zero_msdos_3', '4/4:61620000');
        Checks.Expect('zero_default_3', '4/4:61620000');
        Checks.Expect('zero_windows_4', '5/5:6162000000');
        Checks.Expect('zero_msdos_4', '5/5:6162000000');
        Checks.Expect('zero_default_4', '5/5:6162000000');
        Checks.Expect('zero_windows_5', '6/6:616200006300');
        Checks.Expect('zero_msdos_5', '6/6:616200006300');
        Checks.Expect('zero_default_5', '6/6:616200006300');
        Checks.Expect('zero_windows_6', '7/7:61620000636400');
        Checks.Expect('zero_msdos_6', '7/7:61620000636400');
        Checks.Expect('zero_default_6', '7/7:61620000636400');
        Checks.Expect('zero_windows_7', '7/7:61620000636400');
        Checks.Expect('zero_msdos_7', '7/7:61620000636400');
        Checks.Expect('zero_default_7', '7/7:61620000636400');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteText_ZeroCharacterInside_NoLength_WritesWholeText()
    // CLAIM: Write(Text) without a Length writes zero characters inside a text like any other character on every stream.
    begin
        Initialize();
        WriteAll('zero', ZeroInside());
        Checks.Expect('zero_utf8_nolength', '7/7:61620000636400');
        Checks.Expect('zero_utf16_nolength', '14/14:6100620000000000630064000000');
        Checks.Expect('zero_windows_nolength', '7/7:61620000636400');
        Checks.Expect('zero_msdos_nolength', '7/7:61620000636400');
        Checks.Expect('zero_default_nolength', '7/7:61620000636400');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_LineBreak_CountsTwoCharacters()
    // CLAIM: carriage return and line feed count as one character each and are written as they are.
    var
        V: Text;
    begin
        Initialize();
        V := 'a--b';
        V[2] := 13;
        V[3] := 10;
        EachEncoding('crlf', V, 2);
        EachEncoding('crlf', V, 3);
        EachEncoding('crlf', V, 9);
        Checks.Expect('crlf_utf8_2', '5/5:610D0A6200');
        Checks.Expect('crlf_utf16_2', '10/10:61000D000A0062000000');
        Checks.Expect('crlf_windows_2', '3/3:610D00');
        Checks.Expect('crlf_msdos_2', '3/3:610D00');
        Checks.Expect('crlf_default_2', '3/3:610D00');
        Checks.Expect('crlf_utf8_3', '5/5:610D0A6200');
        Checks.Expect('crlf_utf16_3', '10/10:61000D000A0062000000');
        Checks.Expect('crlf_windows_3', '4/4:610D0A00');
        Checks.Expect('crlf_msdos_3', '4/4:610D0A00');
        Checks.Expect('crlf_default_3', '4/4:610D0A00');
        Checks.Expect('crlf_utf8_9', '5/5:610D0A6200');
        Checks.Expect('crlf_utf16_9', '10/10:61000D000A0062000000');
        Checks.Expect('crlf_windows_9', '5/5:610D0A6200');
        Checks.Expect('crlf_msdos_9', '5/5:610D0A6200');
        Checks.Expect('crlf_default_9', '5/5:610D0A6200');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_CharactersOutsideCodePage_CutLikeAnyOther()
    // CLAIM: characters a code page lacks are written as without a Length, and the Length counts each as one: U+03C0 is p, U+0436 and U+5E74 are question marks, U+0301 is B4 on Windows and D6 on MS-DOS.
    var
        V: Text;
        Len: Integer;
    begin
        Initialize();
        V := 'xπж年x';
        V[5] := 769;
        for Len := 2 to 5 do
            EachEncoding('fit', V, Len);
        WriteAll('fit', V);
        Checks.Expect('fit_utf8_2', '11/11:78CF80D0B6E5B9B4CC8100');
        Checks.Expect('fit_utf16_2', '12/12:7800C0033604745E01030000');
        Checks.Expect('fit_windows_2', '3/3:787000');
        Checks.Expect('fit_msdos_2', '3/3:787000');
        Checks.Expect('fit_default_2', '3/3:787000');
        Checks.Expect('fit_utf8_3', '11/11:78CF80D0B6E5B9B4CC8100');
        Checks.Expect('fit_utf16_3', '12/12:7800C0033604745E01030000');
        Checks.Expect('fit_windows_3', '4/4:78703F00');
        Checks.Expect('fit_msdos_3', '4/4:78703F00');
        Checks.Expect('fit_default_3', '4/4:78703F00');
        Checks.Expect('fit_utf8_4', '11/11:78CF80D0B6E5B9B4CC8100');
        Checks.Expect('fit_utf16_4', '12/12:7800C0033604745E01030000');
        Checks.Expect('fit_windows_4', '5/5:78703F3F00');
        Checks.Expect('fit_msdos_4', '5/5:78703F3F00');
        Checks.Expect('fit_default_4', '5/5:78703F3F00');
        Checks.Expect('fit_utf8_5', '11/11:78CF80D0B6E5B9B4CC8100');
        Checks.Expect('fit_utf16_5', '12/12:7800C0033604745E01030000');
        Checks.Expect('fit_windows_5', '6/6:78703F3FB400');
        Checks.Expect('fit_msdos_5', '6/6:78703F3FD600');
        Checks.Expect('fit_default_5', '6/6:78703F3FD600');
        Checks.Expect('fit_utf8_nolength', '11/11:78CF80D0B6E5B9B4CC8100');
        Checks.Expect('fit_utf16_nolength', '12/12:7800C0033604745E01030000');
        Checks.Expect('fit_windows_nolength', '6/6:78703F3FB400');
        Checks.Expect('fit_msdos_nolength', '6/6:78703F3FD600');
        Checks.Expect('fit_default_nolength', '6/6:78703F3FD600');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_LongText_SameRule()
    // CLAIM: a text of 5000 characters is written whole on a UTF-8 and a UTF-16 stream, and cut at 3 and 4999 on a Windows and an MS-DOS stream.
    var
        Lens: List of [Integer];
        Len: Integer;
    begin
        Initialize();
        Lens.Add(3);
        Lens.Add(4999);
        foreach Len in Lens do begin
            LongText('utf8', Len, TextEncoding::UTF8);
            LongText('utf16', Len, TextEncoding::UTF16);
            LongText('windows', Len, TextEncoding::Windows);
            LongText('msdos', Len, TextEncoding::MSDos);
        end;
        Checks.Expect('utf8_3', '5001/5001');
        Checks.Expect('utf16_3', '10002/10002');
        Checks.Expect('windows_3', '4/4');
        Checks.Expect('msdos_3', '4/4');
        Checks.Expect('utf8_4999', '5001/5001');
        Checks.Expect('utf16_4999', '10002/10002');
        Checks.Expect('windows_4999', '5000/5000');
        Checks.Expect('msdos_4999', '5000/5000');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_ArgumentKinds_Utf8_WriteWholeText()
    // CLAIM: every kind of text argument measured here is written whole on a UTF-8 stream.
    begin
        Initialize();
        EachArgument(TextEncoding::UTF8);
        Checks.Expect('text', '6/6:616263646500');
        Checks.Expect('text5', '6/6:616263646500');
        Checks.Expect('code', '6/6:414243444500');
        Checks.Expect('literal', '6/6:616263646500');
        Checks.Expect('label', '6/6:616263646500');
        Checks.Expect('textconst', '6/6:616263646500');
        Checks.Expect('array', '6/6:616263646500');
        Checks.Expect('result', '7/7:61F09F98806300');
        Checks.Expect('concat', '11/11:6162636465616263646500');
        Checks.Expect('copystr', '5/5:6162636400');
        Checks.Expect('format', '6/6:313233343500');
        Checks.Expect('varianttext', '6/6:616263646500');
        Checks.Expect('variantcode', '6/6:414243444500');
        Checks.Expect('varianttext5', '6/6:616263646500');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_ArgumentKinds_Utf16_WriteWholeText()
    // CLAIM: every kind of text argument measured here is written whole on a UTF-16 stream.
    begin
        Initialize();
        EachArgument(TextEncoding::UTF16);
        Checks.Expect('text', '12/12:610062006300640065000000');
        Checks.Expect('text5', '12/12:610062006300640065000000');
        Checks.Expect('code', '12/12:410042004300440045000000');
        Checks.Expect('literal', '12/12:610062006300640065000000');
        Checks.Expect('label', '12/12:610062006300640065000000');
        Checks.Expect('textconst', '12/12:610062006300640065000000');
        Checks.Expect('array', '12/12:610062006300640065000000');
        Checks.Expect('result', '10/10:61003DD800DE63000000');
        Checks.Expect('concat', '22/22:61006200630064006500610062006300640065000000');
        Checks.Expect('copystr', '10/10:61006200630064000000');
        Checks.Expect('format', '12/12:310032003300340035000000');
        Checks.Expect('varianttext', '12/12:610062006300640065000000');
        Checks.Expect('variantcode', '12/12:410042004300440045000000');
        Checks.Expect('varianttext5', '12/12:610062006300640065000000');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_ArgumentKinds_Windows_OnlyCodeIsNotCut()
    // CLAIM: every kind of text argument measured here is cut on a Windows stream, except a Code and a Variant that holds one.
    begin
        Initialize();
        EachArgument(TextEncoding::Windows);
        Checks.Expect('text', '3/3:616200');
        Checks.Expect('text5', '3/3:616200');
        Checks.Expect('code', '6/6:414243444500');
        Checks.Expect('literal', '3/3:616200');
        Checks.Expect('label', '3/3:616200');
        Checks.Expect('textconst', '3/3:616200');
        Checks.Expect('array', '3/3:616200');
        Checks.Expect('result', '2/2:6100');
        Checks.Expect('concat', '3/3:616200');
        Checks.Expect('copystr', '3/3:616200');
        Checks.Expect('format', '3/3:313200');
        Checks.Expect('varianttext', '3/3:616200');
        Checks.Expect('variantcode', '6/6:414243444500');
        Checks.Expect('varianttext5', '3/3:616200');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_ArgumentKinds_MsDos_OnlyCodeIsNotCut()
    // CLAIM: every kind of text argument measured here is cut on an MS-DOS stream, except a Code and a Variant that holds one.
    begin
        Initialize();
        EachArgument(TextEncoding::MSDos);
        Checks.Expect('text', '3/3:616200');
        Checks.Expect('text5', '3/3:616200');
        Checks.Expect('code', '6/6:414243444500');
        Checks.Expect('literal', '3/3:616200');
        Checks.Expect('label', '3/3:616200');
        Checks.Expect('textconst', '3/3:616200');
        Checks.Expect('array', '3/3:616200');
        Checks.Expect('result', '2/2:6100');
        Checks.Expect('concat', '3/3:616200');
        Checks.Expect('copystr', '3/3:616200');
        Checks.Expect('format', '3/3:313200');
        Checks.Expect('varianttext', '3/3:616200');
        Checks.Expect('variantcode', '6/6:414243444500');
        Checks.Expect('varianttext5', '3/3:616200');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_Statement_WritesSameBytes()
    // CLAIM: Write(Text, Length) as a statement outside a TryFunction writes the same bytes as with its result used.
    begin
        Initialize();
        Statement('utf8', TextEncoding::UTF8);
        Statement('utf16', TextEncoding::UTF16);
        Statement('windows', TextEncoding::Windows);
        Statement('msdos', TextEncoding::MSDos);
        Checks.Expect('utf8_-1', '0/6:616263646500');
        Checks.Expect('utf8_0', '0/6:616263646500');
        Checks.Expect('utf8_1', '0/6:616263646500');
        Checks.Expect('utf8_2', '0/6:616263646500');
        Checks.Expect('utf8_3', '0/6:616263646500');
        Checks.Expect('utf16_-1', '0/12:610062006300640065000000');
        Checks.Expect('utf16_0', '0/12:610062006300640065000000');
        Checks.Expect('utf16_1', '0/12:610062006300640065000000');
        Checks.Expect('utf16_2', '0/12:610062006300640065000000');
        Checks.Expect('utf16_3', '0/12:610062006300640065000000');
        Checks.Expect('windows_-1', '0/6:616263646500');
        Checks.Expect('windows_0', '0/1:00');
        Checks.Expect('windows_1', '0/2:6100');
        Checks.Expect('windows_2', '0/3:616200');
        Checks.Expect('windows_3', '0/4:61626300');
        Checks.Expect('msdos_-1', '0/6:616263646500');
        Checks.Expect('msdos_0', '0/1:00');
        Checks.Expect('msdos_1', '0/2:6100');
        Checks.Expect('msdos_2', '0/3:616200');
        Checks.Expect('msdos_3', '0/4:61626300');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_SeveralWrites_FollowEachOther()
    // CLAIM: writes with and without a Length and WriteText follow one another on one stream; Read(Text) reads each back up to its zero byte.
    begin
        Initialize();
        Sequence('utf8', TextEncoding::UTF8);
        Sequence('utf16', TextEncoding::UTF16);
        Sequence('windows', TextEncoding::Windows);
        Sequence('msdos', TextEncoding::MSDos);
        Checks.Expect('utf8', '0/19:61626300646500666768696A006B6C006D6E00');
        Checks.Expect('utf8_read', '4:abc');
        Checks.Expect('utf8_read', '3:de');
        Checks.Expect('utf8_read', '6:fghij');
        Checks.Expect('utf8_read', '3:kl');
        Checks.Expect('utf8_read', '3:mn');
        Checks.Expect('utf16', '0/38:610062006300000064006500000066006700680069006A0000006B006C0000006D006E000000');
        Checks.Expect('utf16_read', '8:abc');
        Checks.Expect('utf16_read', '6:de');
        Checks.Expect('utf16_read', '12:fghij');
        Checks.Expect('utf16_read', '6:kl');
        Checks.Expect('utf16_read', '6:mn');
        Checks.Expect('windows', '0/14:61620064650066676800006D6E00');
        Checks.Expect('windows_read', '3:ab');
        Checks.Expect('windows_read', '3:de');
        Checks.Expect('windows_read', '4:fgh');
        Checks.Expect('windows_read', '1:');
        Checks.Expect('windows_read', '3:mn');
        Checks.Expect('msdos', '0/14:61620064650066676800006D6E00');
        Checks.Expect('msdos_read', '3:ab');
        Checks.Expect('msdos_read', '3:de');
        Checks.Expect('msdos_read', '4:fgh');
        Checks.Expect('msdos_read', '1:');
        Checks.Expect('msdos_read', '3:mn');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_OtherStreams_SameRule()
    // CLAIM: a stream of a Temp Blob, of a temporary record and one assigned from another variable follow the same rule.
    begin
        Initialize();
        OtherStreams('utf8', TextEncoding::UTF8);
        OtherStreams('utf16', TextEncoding::UTF16);
        OtherStreams('windows', TextEncoding::Windows);
        Checks.Expect('utf8_tempblob', '6/6');
        Checks.Expect('utf8_temporary', '6/6');
        Checks.Expect('utf8_assigned', '6/6:616263646500');
        Checks.Expect('utf16_tempblob', '12/12');
        Checks.Expect('utf16_temporary', '12/12');
        Checks.Expect('utf16_assigned', '12/12:610062006300640065000000');
        Checks.Expect('windows_tempblob', '3/3');
        Checks.Expect('windows_temporary', '3/3');
        Checks.Expect('windows_assigned', '3/3:616200');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteLength_FixedSize_Utf8_OnlyOwnWidthWrites()
    // CLAIM: Write(Value, Length) of a value of a fixed size on a UTF-8 stream writes with the width of its type as Length, two bytes for a Char (its width is 1), and raises InvalidStreamLength for every other Length out of 1, 2, 3, 4, 8, 12 and 16 (0, -1 and 2147483647: OutStream_WriteLength_FixedSize_*_LengthOutOfRange_Refused).
    begin
        Initialize();
        EachFixedSize(TextEncoding::UTF8);
        Checks.Expect('integer_4', '4/4:02010000');
        Checks.Expect('integer_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_4', '4/4:01000000');
        Checks.Expect('boolean_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_8', '8/8:0201000000000000');
        Checks.Expect('biginteger_other', '6 An invalid length 3 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_1', '1/1:07');
        Checks.Expect('byte_other', '6 An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_1', '2/2:E900');
        Checks.Expect('char_other', '6 An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_12', '12/12:400000000000000000150000');
        Checks.Expect('decimal_other', '6 An invalid length 3 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_16', '16/16:030201000504070608090A0B0C0D0E0F');
        Checks.Expect('guid_other', '6 An invalid length 3 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_4', '4/4:01000000');
        Checks.Expect('option_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_4', '4/4:E78F1600');
        Checks.Expect('date_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_4', '4/4:8129B302');
        Checks.Expect('time_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_8', '8/8:817DA07D183A0000');
        Checks.Expect('datetime_other', '6 An invalid length 3 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_8', '8/8:E803000000000000');
        Checks.Expect('duration_other', '6 An invalid length 3 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteLength_FixedSize_Utf16_OnlyOwnWidthWrites()
    // CLAIM: Write(Value, Length) of a value of a fixed size on a UTF-16 stream writes with the width of its type as Length, two bytes for a Char (its width is 1), and raises InvalidStreamLength for every other Length out of 1, 2, 3, 4, 8, 12 and 16 (0, -1 and 2147483647: OutStream_WriteLength_FixedSize_*_LengthOutOfRange_Refused).
    begin
        Initialize();
        EachFixedSize(TextEncoding::UTF16);
        Checks.Expect('integer_4', '4/4:02010000');
        Checks.Expect('integer_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_4', '4/4:01000000');
        Checks.Expect('boolean_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_8', '8/8:0201000000000000');
        Checks.Expect('biginteger_other', '6 An invalid length 3 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_1', '1/1:07');
        Checks.Expect('byte_other', '6 An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_1', '2/2:E900');
        Checks.Expect('char_other', '6 An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_12', '12/12:400000000000000000150000');
        Checks.Expect('decimal_other', '6 An invalid length 3 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_16', '16/16:030201000504070608090A0B0C0D0E0F');
        Checks.Expect('guid_other', '6 An invalid length 3 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_4', '4/4:01000000');
        Checks.Expect('option_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_4', '4/4:E78F1600');
        Checks.Expect('date_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_4', '4/4:8129B302');
        Checks.Expect('time_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_8', '8/8:817DA07D183A0000');
        Checks.Expect('datetime_other', '6 An invalid length 3 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_8', '8/8:E803000000000000');
        Checks.Expect('duration_other', '6 An invalid length 3 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteLength_FixedSize_Windows_OnlyOwnWidthWrites()
    // CLAIM: Write(Value, Length) of a value of a fixed size on a Windows stream writes with the width of its type as Length, one byte for a Char, and raises InvalidStreamLength for every other Length out of 1, 2, 3, 4, 8, 12 and 16 (0, -1 and 2147483647: OutStream_WriteLength_FixedSize_*_LengthOutOfRange_Refused).
    begin
        Initialize();
        EachFixedSize(TextEncoding::Windows);
        Checks.Expect('integer_4', '4/4:02010000');
        Checks.Expect('integer_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_4', '4/4:01000000');
        Checks.Expect('boolean_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_8', '8/8:0201000000000000');
        Checks.Expect('biginteger_other', '6 An invalid length 3 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_1', '1/1:07');
        Checks.Expect('byte_other', '6 An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_1', '1/1:E9');
        Checks.Expect('char_other', '6 An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_12', '12/12:400000000000000000150000');
        Checks.Expect('decimal_other', '6 An invalid length 3 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_16', '16/16:030201000504070608090A0B0C0D0E0F');
        Checks.Expect('guid_other', '6 An invalid length 3 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_4', '4/4:01000000');
        Checks.Expect('option_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_4', '4/4:E78F1600');
        Checks.Expect('date_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_4', '4/4:8129B302');
        Checks.Expect('time_other', '6 An invalid length 3 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_8', '8/8:817DA07D183A0000');
        Checks.Expect('datetime_other', '6 An invalid length 3 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_8', '8/8:E803000000000000');
        Checks.Expect('duration_other', '6 An invalid length 3 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    var
        Checks: Codeunit "Probe Observer";
        Bytes: Codeunit "LT P89 Helper";

    local procedure Initialize()
    var
        Rec: Record "LT P89 Rec";
    begin
        Rec.DeleteAll();
        Clear(Checks);
    end;

    // The result is '<return value>/<number of bytes>:<bytes>'.
    local procedure WriteWithLength(Name: Text; V: Text; Len: Integer; Encoding: TextEncoding)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        N: Integer;
    begin
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out, Encoding);
        Written(Name + '_' + Format(Len, 0, 9), TryWriteLenRet(Out, V, Len, N), N, Rec);
    end;

    // The same text without a Length, on every encoding.
    local procedure WriteAll(Name: Text; V: Text)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        Encodings: List of [Text];
        Encoding: Text;
        N: Integer;
    begin
        Encodings := 'utf8,utf16,windows,msdos,default'.Split(',');
        foreach Encoding in Encodings do begin
            Bytes.Fresh(Rec);
            case Encoding of
                'utf8':
                    Rec.Data.CreateOutStream(Out, TextEncoding::UTF8);
                'utf16':
                    Rec.Data.CreateOutStream(Out, TextEncoding::UTF16);
                'windows':
                    Rec.Data.CreateOutStream(Out, TextEncoding::Windows);
                'msdos':
                    Rec.Data.CreateOutStream(Out, TextEncoding::MSDos);
                else
                    Rec.Data.CreateOutStream(Out);
            end;
            N := Out.Write(V);
            Written(Name + '_' + Encoding + '_nolength', true, N, Rec);
        end;
    end;

    local procedure WriteWithLengthDefault(Name: Text; V: Text; Len: Integer)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        N: Integer;
    begin
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Written(Name + '_' + Format(Len, 0, 9), TryWriteLenRet(Out, V, Len, N), N, Rec);
    end;

    [TryFunction]
    local procedure TryWriteLenRet(var Out: OutStream; V: Text; Len: Integer; var N: Integer)
    begin
        N := Out.Write(V, Len);
    end;

    local procedure Written(Name: Text; Ok: Boolean; N: Integer; var Rec: Record "LT P89 Rec")
    var
        Result: Text;
    begin
        if Ok then
            Result := Format(N)
        else
            Result := 'error:' + GetLastErrorText() + '|' + GetLastErrorCode();
        Rec.Modify();
        Checks.Observe(Name, Result + '/' + Bytes.Dump(Rec));
    end;

    local procedure EachLength(V: Text; Encoding: TextEncoding)
    var
        Len: Integer;
    begin
        for Len := -1 to 6 do
            WriteWithLength('len', V, Len, Encoding);
        WriteWithLength('len', V, 2147483647, Encoding);
        WriteWithLength('len', V, -2147483647, Encoding);
    end;

    local procedure EachEncoding(Name: Text; V: Text; Len: Integer)
    begin
        WriteWithLength(Name + '_utf8', V, Len, TextEncoding::UTF8);
        WriteWithLength(Name + '_utf16', V, Len, TextEncoding::UTF16);
        WriteWithLength(Name + '_windows', V, Len, TextEncoding::Windows);
        WriteWithLength(Name + '_msdos', V, Len, TextEncoding::MSDos);
        WriteWithLengthDefault(Name + '_default', V, Len);
    end;

    // 'a', U+1F600, 'b'
    local procedure SurrogatePair() V: Text
    begin
        V := 'a--b';
        V[2] := 55357;
        V[3] := 56832;
    end;

    // 'ab', two zero characters, 'cd': TextBuilder.Length extends the text with zero characters.
    local procedure ZeroInside(): Text
    var
        Builder: TextBuilder;
    begin
        Builder.Append('ab');
        Builder.Length(4);
        Builder.Append('cd');
        exit(Builder.ToText());
    end;

    local procedure LongText(Name: Text; Len: Integer; Encoding: TextEncoding)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        N: Integer;
    begin
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out, Encoding);
        N := Out.Write(PadStr('', 5000, 'x'), Len);
        Rec.Modify();
        Rec.CalcFields(Data);
        Checks.Observe(Name + '_' + Format(Len, 0, 9), Format(N, 0, 9) + '/' + Format(Rec.Data.Length(), 0, 9));
    end;

    local procedure EachArgument(Encoding: TextEncoding)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        N: Integer;
        Kind: Integer;
        T: Text;
        T5: Text[5];
        C: Code[10];
        V: Variant;
        VC: Variant;
        VT: Variant;
        A: array[2] of Text;
        Lab: Label 'abcde', Locked = true;
        Const: TextConst ENU = 'abcde';
        Names: List of [Text];
    begin
        T := 'abcde';
        T5 := 'abcde';
        C := 'ABCDE';
        V := T;
        VC := C;
        VT := T5;
        A[2] := 'abcde';
        Names := 'text,text5,code,literal,label,textconst,array,result,concat,copystr,format,varianttext,variantcode,varianttext5'.Split(',');
        for Kind := 1 to Names.Count() do begin
            Bytes.Fresh(Rec);
            Rec.Data.CreateOutStream(Out, Encoding);
            case Kind of
                1:
                    N := Out.Write(T, 2);
                2:
                    N := Out.Write(T5, 2);
                3:
                    N := Out.Write(C, 2);
                4:
                    N := Out.Write('abcde', 2);
                5:
                    N := Out.Write(Lab, 2);
                6:
                    N := Out.Write(Const, 2);
                7:
                    N := Out.Write(A[2], 2);
                8:
                    N := Out.Write(SurrogatePair().Replace('b', 'c'), 1);
                9:
                    N := Out.Write(T + T5, 2);
                10:
                    N := Out.Write(CopyStr(T, 1, 4), 2);
                11:
                    N := Out.Write(Format(12345, 0, 9), 2);
                12:
                    N := Out.Write(V, 2);
                13:
                    N := Out.Write(VC, 2);
                14:
                    N := Out.Write(VT, 2);
            end;
            Written(Names.Get(Kind), true, N, Rec);
        end;
    end;

    local procedure Statement(Name: Text; Encoding: TextEncoding)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        Len: Integer;
    begin
        for Len := -1 to 3 do begin
            Bytes.Fresh(Rec);
            Rec.Data.CreateOutStream(Out, Encoding);
            Out.Write('abcde', Len);
            Written(Name + '_' + Format(Len, 0, 9), true, 0, Rec);
        end;
    end;

    local procedure Sequence(Name: Text; Encoding: TextEncoding)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        Ins: InStream;
        T: Text;
        N: Integer;
    begin
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out, Encoding);
        Out.Write('abc', 2);
        Out.Write('de');
        Out.WriteText('fg');
        Out.Write('hij', 1);
        Out.Write('kl', 0);
        Out.Write('mn', 9);
        Written(Name, true, 0, Rec);
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(Ins, Encoding);
        while not Ins.EOS() do begin
            N := Ins.Read(T);
            Checks.Observe(Name + '_read', Format(N) + ':' + T);
        end;
    end;

    local procedure OtherStreams(Name: Text; Encoding: TextEncoding)
    var
        Rec: Record "LT P89 Rec";
        TempRec: Record "LT P89 Rec" temporary;
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Out2: OutStream;
        N: Integer;
    begin
        TempBlob.CreateOutStream(Out, Encoding);
        N := Out.Write('abcde', 2);
        Checks.Observe(Name + '_tempblob', Format(N) + '/' + Format(TempBlob.Length()));
        TempRec.Data.CreateOutStream(Out, Encoding);
        N := Out.Write('abcde', 2);
        Checks.Observe(Name + '_temporary', Format(N) + '/' + Format(TempRec.Data.Length()));
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out, Encoding);
        Out2 := Out;
        N := Out2.Write('abcde', 2);
        Written(Name + '_assigned', true, N, Rec);
    end;

    local procedure EachFixedSize(Encoding: TextEncoding)
    var
        Kind: Integer;
        Names: List of [Text];
        Lens: List of [Integer];
        Len: Integer;
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        N: Integer;
        Refused: Integer;
    begin
        Names := 'integer,boolean,biginteger,byte,char,decimal,guid,option,date,time,datetime,duration'.Split(',');
        Lens.Add(1);
        Lens.Add(2);
        Lens.Add(4);
        Lens.Add(8);
        Lens.Add(12);
        Lens.Add(16);
        Lens.Add(3);
        for Kind := 1 to Names.Count() do begin
            Refused := 0;
            foreach Len in Lens do begin
                Bytes.Fresh(Rec);
                Rec.Data.CreateOutStream(Out, Encoding);
                N := 0;
                if TryWriteFixed(Out, Kind, Len, N) then
                    Written(Names.Get(Kind) + '_' + Format(Len), true, N, Rec)
                else
                    Refused += 1;
            end;
            Checks.Observe(Names.Get(Kind) + '_other', Format(Refused) + ' ' + GetLastErrorText() + '|' + GetLastErrorCode() + '/' + Bytes.Dump(Rec));
        end;
    end;

    [TryFunction]
    local procedure TryWriteFixed(var Out: OutStream; Kind: Integer; Len: Integer; var N: Integer)
    var
        I: Integer;
        Bo: Boolean;
        Bi: BigInteger;
        By: Byte;
        Ch: Char;
        De: Decimal;
        Gu: Guid;
        Op: Option A,B,C;
        Da: Date;
        Ti: Time;
        Dt: DateTime;
        Du: Duration;
    begin
        I := 258;
        Bo := true;
        Bi := 258;
        By := 7;
        Ch := 233;
        De := 1.5;
        Gu := '{00010203-0405-0607-0809-0A0B0C0D0E0F}';
        Op := Op::B;
        Da := 20240305D;
        Ti := 123456T;
        Dt := CreateDateTime(Da, Ti);
        Du := 1000;
        case Kind of
            1:
                N := Out.Write(I, Len);
            2:
                N := Out.Write(Bo, Len);
            3:
                N := Out.Write(Bi, Len);
            4:
                N := Out.Write(By, Len);
            5:
                N := Out.Write(Ch, Len);
            6:
                N := Out.Write(De, Len);
            7:
                N := Out.Write(Gu, Len);
            8:
                N := Out.Write(Op, Len);
            9:
                N := Out.Write(Da, Len);
            10:
                N := Out.Write(Ti, Len);
            11:
                N := Out.Write(Dt, Len);
            12:
                N := Out.Write(Du, Len);
        end;
    end;

    [Test]
    procedure OutStream_WriteChar_Utf8_WithAndWithoutLength()
    // CLAIM: Write(Char) and Write(Char, 1) on a stream of the encoding UTF8 write two bytes, the UTF-16 unit, and no terminator; any other Length raises InvalidStreamLength, with the result used and as a statement.
    begin
        Initialize();
        EachChar(TextEncoding::UTF8);
        Checks.Expect('char97_length1', '2/2:6100');
        Checks.Expect('char97_nolength', '2/2:6100');
        Checks.Expect('char233_length1', '2/2:E900');
        Checks.Expect('char233_nolength', '2/2:E900');
        Checks.Expect('char8364_length1', '2/2:AC20');
        Checks.Expect('char8364_nolength', '2/2:AC20');
        Checks.Expect('char1046_length1', '2/2:1604');
        Checks.Expect('char1046_nolength', '2/2:1604');
        Checks.Expect('char0_length1', '2/2:0000');
        Checks.Expect('char0_nolength', '2/2:0000');
        Checks.Expect('char55357_length1', '2/2:3DD8');
        Checks.Expect('char55357_nolength', '2/2:3DD8');
        Checks.Expect('char233_length-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length2', 'error:An invalid length 2 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement2', 'error:An invalid length 2 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length3', 'error:An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement3', 'error:An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteChar_Utf16_WithAndWithoutLength()
    // CLAIM: Write(Char) and Write(Char, 1) on a stream of the encoding UTF16 write two bytes, the UTF-16 unit, and no terminator; any other Length raises InvalidStreamLength, with the result used and as a statement.
    begin
        Initialize();
        EachChar(TextEncoding::UTF16);
        Checks.Expect('char97_length1', '2/2:6100');
        Checks.Expect('char97_nolength', '2/2:6100');
        Checks.Expect('char233_length1', '2/2:E900');
        Checks.Expect('char233_nolength', '2/2:E900');
        Checks.Expect('char8364_length1', '2/2:AC20');
        Checks.Expect('char8364_nolength', '2/2:AC20');
        Checks.Expect('char1046_length1', '2/2:1604');
        Checks.Expect('char1046_nolength', '2/2:1604');
        Checks.Expect('char0_length1', '2/2:0000');
        Checks.Expect('char0_nolength', '2/2:0000');
        Checks.Expect('char55357_length1', '2/2:3DD8');
        Checks.Expect('char55357_nolength', '2/2:3DD8');
        Checks.Expect('char233_length-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length2', 'error:An invalid length 2 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement2', 'error:An invalid length 2 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length3', 'error:An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement3', 'error:An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteChar_Windows_WithAndWithoutLength()
    // CLAIM: Write(Char) and Write(Char, 1) on a stream of the encoding Windows write one byte of the code page and no terminator; any other Length raises InvalidStreamLength, with the result used and as a statement.
    begin
        Initialize();
        EachChar(TextEncoding::Windows);
        Checks.Expect('char97_length1', '1/1:61');
        Checks.Expect('char97_nolength', '1/1:61');
        Checks.Expect('char233_length1', '1/1:E9');
        Checks.Expect('char233_nolength', '1/1:E9');
        Checks.Expect('char8364_length1', '1/1:80');
        Checks.Expect('char8364_nolength', '1/1:80');
        Checks.Expect('char1046_length1', '1/1:3F');
        Checks.Expect('char1046_nolength', '1/1:3F');
        Checks.Expect('char0_length1', '1/1:00');
        Checks.Expect('char0_nolength', '1/1:00');
        Checks.Expect('char55357_length1', '1/1:3F');
        Checks.Expect('char55357_nolength', '1/1:3F');
        Checks.Expect('char233_length-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length2', 'error:An invalid length 2 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement2', 'error:An invalid length 2 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length3', 'error:An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement3', 'error:An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteChar_MsDos_WithAndWithoutLength()
    // CLAIM: Write(Char) and Write(Char, 1) on a stream of the encoding MSDos write one byte of the code page and no terminator; any other Length raises InvalidStreamLength, with the result used and as a statement.
    begin
        Initialize();
        EachChar(TextEncoding::MSDos);
        Checks.Expect('char97_length1', '1/1:61');
        Checks.Expect('char97_nolength', '1/1:61');
        Checks.Expect('char233_length1', '1/1:82');
        Checks.Expect('char233_nolength', '1/1:82');
        Checks.Expect('char8364_length1', '1/1:B1');
        Checks.Expect('char8364_nolength', '1/1:B1');
        Checks.Expect('char1046_length1', '1/1:3F');
        Checks.Expect('char1046_nolength', '1/1:3F');
        Checks.Expect('char0_length1', '1/1:00');
        Checks.Expect('char0_nolength', '1/1:00');
        Checks.Expect('char55357_length1', '1/1:3F');
        Checks.Expect('char55357_nolength', '1/1:3F');
        Checks.Expect('char233_length-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length2', 'error:An invalid length 2 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement2', 'error:An invalid length 2 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_length3', 'error:An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char233_statement3', 'error:An invalid length 3 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteChar_InVariant_Raises()
    // CLAIM: Write of a Variant that holds a Char raises NotSupportedType on every encoding, with a Length and without one.
    begin
        Initialize();
        CharInVariant('utf8', TextEncoding::UTF8);
        CharInVariant('utf16', TextEncoding::UTF16);
        CharInVariant('windows', TextEncoding::Windows);
        CharInVariant('msdos', TextEncoding::MSDos);
        Checks.Expect('utf8_length1', 'error:The type Char is not supported.|NotSupportedType/0:');
        Checks.Expect('utf8_nolength', 'error:The type Char is not supported.|NotSupportedType/0:');
        Checks.Expect('utf16_length1', 'error:The type Char is not supported.|NotSupportedType/0:');
        Checks.Expect('utf16_nolength', 'error:The type Char is not supported.|NotSupportedType/0:');
        Checks.Expect('windows_length1', 'error:The type Char is not supported.|NotSupportedType/0:');
        Checks.Expect('windows_nolength', 'error:The type Char is not supported.|NotSupportedType/0:');
        Checks.Expect('msdos_length1', 'error:The type Char is not supported.|NotSupportedType/0:');
        Checks.Expect('msdos_nolength', 'error:The type Char is not supported.|NotSupportedType/0:');
        Checks.Verify();
    end;

    // 'a', e acute, the euro sign, a Cyrillic letter, a zero character and half of a surrogate pair.
    local procedure EachChar(Encoding: TextEncoding)
    var
        Codes: List of [Integer];
        CharCode: Integer;
        Len: Integer;
    begin
        Codes.Add(97);
        Codes.Add(233);
        Codes.Add(8364);
        Codes.Add(1046);
        Codes.Add(0);
        Codes.Add(55357);
        foreach CharCode in Codes do begin
            OneChar(CharCode, 1, true, Encoding);
            OneChar(CharCode, 1, false, Encoding);
        end;
        for Len := -1 to 3 do
            if Len <> 1 then begin
                OneChar(233, Len, true, Encoding);
                OneChar(233, Len, false, Encoding);
            end;
    end;

    // With WithLength = false the call has no Length.
    local procedure OneChar(CharCode: Integer; Len: Integer; WithLength: Boolean; Encoding: TextEncoding)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        N: Integer;
        Ch: Char;
        Ok: Boolean;
    begin
        Ch := CharCode;
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out, Encoding);
        if WithLength then
            Written('char' + Format(CharCode, 0, 9) + '_length' + Format(Len, 0, 9), TryWriteChar(Out, Ch, Len, N), N, Rec)
        else
            if Len = 1 then begin
                N := Out.Write(Ch);
                Written('char' + Format(CharCode, 0, 9) + '_nolength', true, N, Rec);
            end else begin
                Ok := TryWriteCharStatement(Out, Ch, Len);
                Written('char' + Format(CharCode, 0, 9) + '_statement' + Format(Len, 0, 9), Ok, 0, Rec);
            end;
    end;

    [TryFunction]
    local procedure TryWriteChar(var Out: OutStream; Ch: Char; Len: Integer; var N: Integer)
    begin
        N := Out.Write(Ch, Len);
    end;

    [TryFunction]
    local procedure TryWriteCharStatement(var Out: OutStream; Ch: Char; Len: Integer)
    begin
        Out.Write(Ch, Len);
    end;

    local procedure CharInVariant(Name: Text; Encoding: TextEncoding)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        N: Integer;
        Ch: Char;
        V: Variant;
    begin
        Ch := 233;
        V := Ch;
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out, Encoding);
        Written(Name + '_length1', TryWriteVariant(Out, V, 1, N), N, Rec);
        N := 0;
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out, Encoding);
        Written(Name + '_nolength', TryWriteVariant(Out, V, 0, N), N, Rec);
    end;

    // Len = 0: the call has no Length.
    [TryFunction]
    local procedure TryWriteVariant(var Out: OutStream; V: Variant; Len: Integer; var N: Integer)
    begin
        if Len = 0 then
            N := Out.Write(V)
        else
            N := Out.Write(V, Len);
    end;

    [Test]
    procedure OutStream_WriteTextLength_RecordFields_LikeTheirType()
    // CLAIM: a Text field and a Code field of a record are written like a variable of their type: whole on UTF-8 and UTF-16, a Text cut and a Code whole on Windows and MS-DOS.
    begin
        Initialize();
        RecordFields('utf8', TextEncoding::UTF8);
        RecordFields('utf16', TextEncoding::UTF16);
        RecordFields('windows', TextEncoding::Windows);
        RecordFields('msdos', TextEncoding::MSDos);
        Checks.Expect('utf8_textfield', '6/6:616263646500');
        Checks.Expect('utf8_codefield', '6/6:414243444500');
        Checks.Expect('utf16_textfield', '12/12:610062006300640065000000');
        Checks.Expect('utf16_codefield', '12/12:410042004300440045000000');
        Checks.Expect('windows_textfield', '3/3:616200');
        Checks.Expect('windows_codefield', '6/6:414243444500');
        Checks.Expect('msdos_textfield', '3/3:616200');
        Checks.Expect('msdos_codefield', '6/6:414243444500');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteLength_FixedSize_Utf8_LengthOutOfRange_Refused()
    // CLAIM: Write(Value, Length) of a value of a fixed size on a UTF-8 stream raises InvalidStreamLength for the lengths 0, -1 and 2147483647, and writes nothing.
    begin
        Initialize();
        EachLengthOutOfRange(TextEncoding::UTF8);
        Checks.Expect('integer_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('integer_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('integer_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_0', 'error:An invalid length 0 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_-1', 'error:An invalid length -1 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_0', 'error:An invalid length 0 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_-1', 'error:An invalid length -1 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteLength_FixedSize_Utf16_LengthOutOfRange_Refused()
    // CLAIM: Write(Value, Length) of a value of a fixed size on a UTF-16 stream raises InvalidStreamLength for the lengths 0, -1 and 2147483647, and writes nothing.
    begin
        Initialize();
        EachLengthOutOfRange(TextEncoding::UTF16);
        Checks.Expect('integer_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('integer_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('integer_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_0', 'error:An invalid length 0 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_-1', 'error:An invalid length -1 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_0', 'error:An invalid length 0 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_-1', 'error:An invalid length -1 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteLength_FixedSize_Windows_LengthOutOfRange_Refused()
    // CLAIM: Write(Value, Length) of a value of a fixed size on a Windows stream raises InvalidStreamLength for the lengths 0, -1 and 2147483647, and writes nothing.
    begin
        Initialize();
        EachLengthOutOfRange(TextEncoding::Windows);
        Checks.Expect('integer_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('integer_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('integer_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_0', 'error:An invalid length 0 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_-1', 'error:An invalid length -1 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_0', 'error:An invalid length 0 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_-1', 'error:An invalid length -1 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteLength_FixedSize_MsDos_LengthOutOfRange_Refused()
    // CLAIM: Write(Value, Length) of a value of a fixed size on an MS-DOS stream raises InvalidStreamLength for the lengths 0, -1 and 2147483647, and writes nothing.
    begin
        Initialize();
        EachLengthOutOfRange(TextEncoding::MSDos);
        Checks.Expect('integer_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('integer_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('integer_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('boolean_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('biginteger_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('byte_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_0', 'error:An invalid length 0 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_-1', 'error:An invalid length -1 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('char_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 1 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_0', 'error:An invalid length 0 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_-1', 'error:An invalid length -1 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('decimal_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 12 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_0', 'error:An invalid length 0 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_-1', 'error:An invalid length -1 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('guid_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 16 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('option_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('date_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_0', 'error:An invalid length 0 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_-1', 'error:An invalid length -1 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('time_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 4 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('datetime_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_0', 'error:An invalid length 0 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_-1', 'error:An invalid length -1 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Expect('duration_2147483647', 'error:An invalid length 2147483647 was specified in stream function. 8 was expected.|InvalidStreamLength/0:');
        Checks.Verify();
    end;

    local procedure RecordFields(Name: Text; Encoding: TextEncoding)
    var
        Universal: Record "ALT Universal";
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        N: Integer;
    begin
        Universal."Text Field" := 'abcde';
        Universal."Code Field" := 'ABCDE';
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out, Encoding);
        N := Out.Write(Universal."Text Field", 2);
        Written(Name + '_textfield', true, N, Rec);
        Bytes.Fresh(Rec);
        Rec.Data.CreateOutStream(Out, Encoding);
        N := Out.Write(Universal."Code Field", 2);
        Written(Name + '_codefield', true, N, Rec);
    end;

    local procedure EachLengthOutOfRange(Encoding: TextEncoding)
    var
        Kind: Integer;
        Names: List of [Text];
        Lens: List of [Integer];
        Len: Integer;
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        N: Integer;
    begin
        Names := 'integer,boolean,biginteger,byte,char,decimal,guid,option,date,time,datetime,duration'.Split(',');
        Lens.Add(0);
        Lens.Add(-1);
        Lens.Add(2147483647);
        for Kind := 1 to Names.Count() do
            foreach Len in Lens do begin
                Bytes.Fresh(Rec);
                Rec.Data.CreateOutStream(Out, Encoding);
                N := 0;
                Written(Names.Get(Kind) + '_' + Format(Len, 0, 9), TryWriteFixed(Out, Kind, Len, N), N, Rec);
            end;
    end;
}
