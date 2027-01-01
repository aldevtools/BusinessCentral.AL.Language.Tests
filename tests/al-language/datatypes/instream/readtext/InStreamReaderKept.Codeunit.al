// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-createinstream-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app), own table 99977 "LT ISR Blob"
// Probe: AL Runner (an InStream variable keeps the decoder of its first text read). Written against a local BC 28.5 service tier;
//   every literal asserted below is what that tier produced. 27.5 and 29.0 were not measured locally.
// Facts: an InStream VARIABLE whose UTF8 or UTF16 Blob stream was read as text (ReadText, ReadText with length 1, Read(Text),
//   Read(Text, 5), BigText.Read) keeps that decoder. A later CreateInStream(UTF8 or UTF16) on the same variable decodes with it,
//   while the number ReadText and Read(Text) return still follows the new stream. Read(Byte), CopyStream and a stream that was never
//   read keep nothing. MSDos, Windows and default streams are not affected and do not drop the kept decoder. Clear keeps it.
//   ":=" neither copies nor drops it. A by-value or var parameter and a global variable used by a later test see the same one.
//   Another Blob, and a temporary record's Blob, follow the same rule. A stream from HttpContent.ReadAs is not affected by it.
//   OutStream created again writes in its new encoding. codeunit 75043 "OutStream WriteText Accent" already reuses one variable
//   for UTF8 then UTF16; this file does not repeat its cells.
//   In the values, INVALID stands for the error text "Invalid data encountered in stream, unable to read text.".
// Not measured: BC 27.5 and 29.0; a first text read on a stream that is not from a Blob field (HttpContent first, then Blob, gave
//   no effect; File, resource and Media streams were not tried); ClearAll; arrays of InStream; InStream.Position or ResetPosition
//   before the read; ReadText with a length above 1; Read(Text) and BigText.Read over data with a zero byte (as Write(Text) leaves);
//   Read(Text, Length) that cuts the text; an empty first stream; a character cut off at the end of the data.
// BC versions: 27, 28, 29

table 99977 "LT ISR Blob"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 99899 "LT ISR Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        GlobalInS: InStream;

    local procedure HexOf(C: Text): Integer
    var
        Digits: Text;
    begin
        Digits := '0123456789ABCDEF';
        exit(StrPos(Digits, C) - 1);
    end;

    local procedure Put(var Blob: Record "LT ISR Blob"; Hex: Text)
    var
        OutS: OutStream;
        B: Byte;
        i: Integer;
    begin
        Clear(Blob);
        Blob.Data.CreateOutStream(OutS);
        for i := 1 to StrLen(Hex) div 2 do begin
            B := HexOf(CopyStr(Hex, 2 * i - 1, 1)) * 16 + HexOf(CopyStr(Hex, 2 * i, 1));
            OutS.Write(B);
        end;
    end;

    local procedure Codes(T: Text): Text
    var
        i: Integer;
        U: Integer;
        R: Text;
    begin
        for i := 1 to StrLen(T) do begin
            U := T[i];
            R += Format(U) + ' ';
        end;
        exit(R);
    end;

    // K: T ReadText, L ReadText(Text,1), R Read(Text), N Read(Text,5), E Read(Byte), G BigText.Read, C CopyStream, Z nothing
    [TryFunction]
    local procedure TryRead(var InS: InStream; K: Text; var Res: Text)
    var
        Back: Text;
        N: Integer;
        B: Byte;
        Big: BigText;
        Blob: Record "LT ISR Blob";
        OutS: OutStream;
        In2: InStream;
        Cd: Code[250];
    begin
        case K of
            'T':
                N := InS.ReadText(Back);
            'L':
                N := InS.ReadText(Back, 1);
            '2':
                N := InS.ReadText(Back, 2);
            '9':
                N := InS.ReadText(Back, 100);
            'K':
                begin
                    N := InS.Read(Cd);
                    Back := Cd;
                end;
            'J':
                begin
                    N := InS.Read(Cd, 100);
                    Back := Cd;
                end;
            'R':
                N := InS.Read(Back);
            'N':
                N := InS.Read(Back, 5);
            'E':
                begin
                    N := InS.Read(B);
                    N := B;
                end;
            'G':
                begin
                    Big.Read(InS);
                    Big.GetSubText(Back, 1);
                end;
            'C':
                begin
                    Blob.Data.CreateOutStream(OutS);
                    CopyStream(OutS, InS);
                    Blob.Data.CreateInStream(In2);
                    while not In2.EOS() do begin
                        In2.Read(B);
                        N := B;
                        Back += Format(N) + ',';
                    end;
                end;
        end;
        Res := Format(N) + ':' + Codes(Back);
    end;

    // The result is "number read or returned":"UTF-16 code units of the text".
    local procedure One(var InS: InStream; K: Text): Text
    var
        Res: Text;
    begin
        if K = 'Z' then
            exit('-');
        ClearLastError();
        if TryRead(InS, K, Res) then
            exit(Res);
        if GetLastErrorText() = 'Invalid data encountered in stream, unable to read text.' then
            exit('INVALID');
        exit('ERR ' + GetLastErrorText());
    end;

    // D no TextEncoding, M MSDos, 8 UTF8, 6 UTF16, W Windows
    local procedure Make(var Blob: Record "LT ISR Blob"; var InS: InStream; E: Text)
    begin
        case E of
            'D':
                Blob.Data.CreateInStream(InS);
            'M':
                Blob.Data.CreateInStream(InS, TextEncoding::MSDos);
            '8':
                Blob.Data.CreateInStream(InS, TextEncoding::UTF8);
            '6':
                Blob.Data.CreateInStream(InS, TextEncoding::UTF16);
            'W':
                Blob.Data.CreateInStream(InS, TextEncoding::Windows);
        end;
    end;

    // One variable: create with E1, read K1, create again with E2 on the same Blob, read K2.
    local procedure Pair(Hex: Text; E1: Text; K1: Text; E2: Text; K2: Text)
    var
        Blob: Record "LT ISR Blob";
        InS: InStream;
        R: Text;
    begin
        Put(Blob, Hex);
        Make(Blob, InS, E1);
        R := One(InS, K1) + '|';
        Make(Blob, InS, E2);
        Observer.Observe(E1 + K1 + E2 + K2, R + One(InS, K2));
    end;

    local procedure Kinds(Hex: Text; E1: Text; E2: Text)
    var
        L: Text;
        i: Integer;
    begin
        L := 'LRNEGCZ';
        for i := 1 to StrLen(L) do
            Pair(Hex, E1, CopyStr(L, i, 1), E2, 'T');
        for i := 1 to StrLen(L) - 1 do
            Pair(Hex, E1, 'T', E2, CopyStr(L, i, 1));
    end;

    [Test]
    procedure FirstReadKind_Utf8ThenUtf16_InvalidBytes()
    begin
        Kinds('65D678', '8', '6');
        Observer.Expect('8L6T', '1:101 |INVALID');
        Observer.Expect('8R6T', 'INVALID|INVALID');
        Observer.Expect('8N6T', 'INVALID|INVALID');
        Observer.Expect('8E6T', '101:|2:54885 ');
        Observer.Expect('8G6T', 'INVALID|INVALID');
        Observer.Expect('8C6T', '120:49 48 49 44 50 49 52 44 49 50 48 44 |2:54885 ');
        Observer.Expect('8Z6T', '-|2:54885 ');
        Observer.Expect('8T6L', 'INVALID|2:101 ');
        Observer.Expect('8T6R', 'INVALID|INVALID');
        Observer.Expect('8T6N', 'INVALID|INVALID');
        Observer.Expect('8T6E', 'INVALID|101:');
        Observer.Expect('8T6G', 'INVALID|INVALID');
        Observer.Expect('8T6C', 'INVALID|120:49 48 49 44 50 49 52 44 49 50 48 44 ');
        Observer.Verify();
    end;

    [Test]
    procedure FirstReadKind_Utf16ThenUtf8_InvalidBytes()
    begin
        Kinds('65D678', '6', '8');
        Observer.Expect('6L8T', '2:54885 |3:54885 ');
        Observer.Expect('6R8T', '4:54885 |3:54885 ');
        Observer.Expect('6N8T', '4:54885 |3:54885 ');
        Observer.Expect('6E8T', '101:|INVALID');
        Observer.Expect('6G8T', '0:54885 |3:54885 ');
        Observer.Expect('6C8T', '120:49 48 49 44 50 49 52 44 49 50 48 44 |INVALID');
        Observer.Expect('6Z8T', '-|INVALID');
        Observer.Expect('6T8L', '2:54885 |3:54885 ');
        Observer.Expect('6T8R', '2:54885 |4:54885 ');
        Observer.Expect('6T8N', '2:54885 |4:54885 ');
        Observer.Expect('6T8E', '2:54885 |101:');
        Observer.Expect('6T8G', '2:54885 |0:54885 ');
        Observer.Expect('6T8C', '2:54885 |120:49 48 49 44 50 49 52 44 49 50 48 44 ');
        Observer.Verify();
    end;

    [Test]
    procedure FirstReadKind_Utf8ThenUtf16_Utf8Bytes()
    begin
        Kinds('65CC8178', '8', '6');
        Observer.Expect('8L6T', '1:101 |6:101 769 120 ');
        Observer.Expect('8R6T', '5:101 769 120 |6:101 769 120 ');
        Observer.Expect('8N6T', '5:101 769 120 |6:101 769 120 ');
        Observer.Expect('8E6T', '101:|4:52325 30849 ');
        Observer.Expect('8G6T', '0:101 769 120 |6:101 769 120 ');
        Observer.Expect('8C6T', '120:49 48 49 44 50 48 52 44 49 50 57 44 49 50 48 44 |4:52325 30849 ');
        Observer.Expect('8Z6T', '-|4:52325 30849 ');
        Observer.Expect('8T6L', '4:101 769 120 |2:101 ');
        Observer.Expect('8T6R', '4:101 769 120 |8:101 769 120 ');
        Observer.Expect('8T6N', '4:101 769 120 |8:101 769 120 ');
        Observer.Expect('8T6E', '4:101 769 120 |101:');
        Observer.Expect('8T6G', '4:101 769 120 |0:101 769 120 ');
        Observer.Expect('8T6C', '4:101 769 120 |120:49 48 49 44 50 48 52 44 49 50 57 44 49 50 48 44 ');
        Observer.Verify();
    end;

    [Test]
    procedure FirstReadKind_Utf16ThenUtf8_Utf8Bytes()
    begin
        Kinds('65CC8178', '6', '8');
        Observer.Expect('6L8T', '2:52325 |6:52325 30849 ');
        Observer.Expect('6R8T', '6:52325 30849 |6:52325 30849 ');
        Observer.Expect('6N8T', '6:52325 30849 |6:52325 30849 ');
        Observer.Expect('6E8T', '101:|4:101 769 120 ');
        Observer.Expect('6G8T', '0:52325 30849 |6:52325 30849 ');
        Observer.Expect('6C8T', '120:49 48 49 44 50 48 52 44 49 50 57 44 49 50 48 44 |4:101 769 120 ');
        Observer.Expect('6Z8T', '-|4:101 769 120 ');
        Observer.Expect('6T8L', '4:52325 30849 |3:52325 ');
        Observer.Expect('6T8R', '4:52325 30849 |7:52325 30849 ');
        Observer.Expect('6T8N', '4:52325 30849 |7:52325 30849 ');
        Observer.Expect('6T8E', '4:52325 30849 |101:');
        Observer.Expect('6T8G', '4:52325 30849 |0:52325 30849 ');
        Observer.Expect('6T8C', '4:52325 30849 |120:49 48 49 44 50 48 52 44 49 50 57 44 49 50 48 44 ');
        Observer.Verify();
    end;

    // One variable, one creation per letter of Seq; a read after each one when ReadAll, else after the last only.
    local procedure Chain(Seq: Text; ReadAll: Boolean)
    var
        Blob: Record "LT ISR Blob";
        InS: InStream;
        R: Text;
        i: Integer;
    begin
        Put(Blob, '65D678');
        for i := 1 to StrLen(Seq) do begin
            Make(Blob, InS, CopyStr(Seq, i, 1));
            if ReadAll or (i = StrLen(Seq)) then
                R += One(InS, 'T') + '|';
        end;
        Observer.Observe(Seq, R);
    end;

    local procedure Matrix(ReadAll: Boolean)
    var
        L: Text;
        i: Integer;
        j: Integer;
    begin
        L := 'DM86W';
        for i := 1 to 5 do
            for j := 1 to 5 do
                Chain(CopyStr(L, i, 1) + CopyStr(L, j, 1), ReadAll);
    end;

    [Test]
    procedure EncodingPairs_FirstStreamRead()
    begin
        Matrix(true);
        Observer.Expect('DD', '3:101 180 120 |3:101 180 120 |');
        Observer.Expect('DM', '3:101 180 120 |3:101 180 120 |');
        Observer.Expect('D8', '3:101 180 120 |INVALID|');
        Observer.Expect('D6', '3:101 180 120 |2:54885 |');
        Observer.Expect('DW', '3:101 180 120 |3:101 214 120 |');
        Observer.Expect('MD', '3:101 180 120 |3:101 180 120 |');
        Observer.Expect('MM', '3:101 180 120 |3:101 180 120 |');
        Observer.Expect('M8', '3:101 180 120 |INVALID|');
        Observer.Expect('M6', '3:101 180 120 |2:54885 |');
        Observer.Expect('MW', '3:101 180 120 |3:101 214 120 |');
        Observer.Expect('8D', 'INVALID|3:101 180 120 |');
        Observer.Expect('8M', 'INVALID|3:101 180 120 |');
        Observer.Expect('88', 'INVALID|INVALID|');
        Observer.Expect('86', 'INVALID|INVALID|');
        Observer.Expect('8W', 'INVALID|3:101 214 120 |');
        Observer.Expect('6D', '2:54885 |3:101 180 120 |');
        Observer.Expect('6M', '2:54885 |3:101 180 120 |');
        Observer.Expect('68', '2:54885 |3:54885 |');
        Observer.Expect('66', '2:54885 |2:54885 |');
        Observer.Expect('6W', '2:54885 |3:101 214 120 |');
        Observer.Expect('WD', '3:101 214 120 |3:101 180 120 |');
        Observer.Expect('WM', '3:101 214 120 |3:101 180 120 |');
        Observer.Expect('W8', '3:101 214 120 |INVALID|');
        Observer.Expect('W6', '3:101 214 120 |2:54885 |');
        Observer.Expect('WW', '3:101 214 120 |3:101 214 120 |');
        Observer.Verify();
    end;

    [Test]
    procedure EncodingPairs_FirstStreamNeverRead()
    begin
        Matrix(false);
        Observer.Expect('DD', '3:101 180 120 |');
        Observer.Expect('DM', '3:101 180 120 |');
        Observer.Expect('D8', 'INVALID|');
        Observer.Expect('D6', '2:54885 |');
        Observer.Expect('DW', '3:101 214 120 |');
        Observer.Expect('MD', '3:101 180 120 |');
        Observer.Expect('MM', '3:101 180 120 |');
        Observer.Expect('M8', 'INVALID|');
        Observer.Expect('M6', '2:54885 |');
        Observer.Expect('MW', '3:101 214 120 |');
        Observer.Expect('8D', '3:101 180 120 |');
        Observer.Expect('8M', '3:101 180 120 |');
        Observer.Expect('88', 'INVALID|');
        Observer.Expect('86', '2:54885 |');
        Observer.Expect('8W', '3:101 214 120 |');
        Observer.Expect('6D', '3:101 180 120 |');
        Observer.Expect('6M', '3:101 180 120 |');
        Observer.Expect('68', 'INVALID|');
        Observer.Expect('66', '2:54885 |');
        Observer.Expect('6W', '3:101 214 120 |');
        Observer.Expect('WD', '3:101 180 120 |');
        Observer.Expect('WM', '3:101 180 120 |');
        Observer.Expect('W8', 'INVALID|');
        Observer.Expect('W6', '2:54885 |');
        Observer.Expect('WW', '3:101 214 120 |');
        Observer.Verify();
    end;

    [Test]
    procedure EncodingChains()
    begin
        Chain('866', true);
        Chain('8W6', true);
        Chain('W86', true);
        Chain('686', true);
        Chain('D866', true);
        Chain('DM86W6', true);
        Chain('W66', true);
        Chain('6W68', true);
        Observer.Expect('866', 'INVALID|INVALID|INVALID|');
        Observer.Expect('8W6', 'INVALID|3:101 214 120 |INVALID|');
        Observer.Expect('W86', '3:101 214 120 |INVALID|INVALID|');
        Observer.Expect('686', '2:54885 |3:54885 |2:54885 |');
        Observer.Expect('D866', '3:101 180 120 |INVALID|INVALID|INVALID|');
        Observer.Expect('DM86W6', '3:101 180 120 |3:101 180 120 |INVALID|INVALID|3:101 214 120 |INVALID|');
        Observer.Expect('W66', '3:101 214 120 |2:54885 |2:54885 |');
        Observer.Expect('6W68', '2:54885 |3:101 214 120 |2:54885 |3:54885 |');
        Observer.Verify();
    end;

    [Test]
    procedure TwoBlobsAndTwoVariables()
    var
        Blob: Record "LT ISR Blob";
        Blob2: Record "LT ISR Blob";
        InS: InStream;
        InS2: InStream;
        InS3: InStream;
    begin
        Put(Blob, '65D678');
        Put(Blob2, '61006200');
        Make(Blob, InS, '8');
        Observer.Observe('firstUtf8', One(InS, 'T'));
        Make(Blob2, InS, '6');
        Observer.Observe('otherBlob8then6', One(InS, 'T'));
        Make(Blob2, InS3, '6');
        Observer.Observe('firstUtf16', One(InS3, 'T'));
        Make(Blob, InS3, '8');
        Observer.Observe('otherBlob6then8', One(InS3, 'T'));
        Make(Blob2, InS2, '6');
        Observer.Observe('freshVariableUtf16', One(InS2, 'T'));
        Make(Blob, InS, '6');
        Observer.Observe('firstVariableAgain', One(InS, 'T'));
        Make(Blob, InS3, '8');
        Observer.Observe('secondVariableAgain', One(InS3, 'T'));
        Observer.Expect('firstUtf8', 'INVALID');
        Observer.Expect('otherBlob8then6', '2:97 ');
        Observer.Expect('firstUtf16', '4:97 98 ');
        Observer.Expect('otherBlob6then8', '3:54885 ');
        Observer.Expect('freshVariableUtf16', '4:97 98 ');
        Observer.Expect('firstVariableAgain', 'INVALID');
        Observer.Expect('secondVariableAgain', '3:54885 ');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecordBlob()
    var
        TempBlob: Record "LT ISR Blob" temporary;
        InS: InStream;
        InS2: InStream;
        InS3: InStream;
    begin
        Put(TempBlob, '65D678');
        TempBlob.Insert();
        TempBlob.CalcFields(Data);
        Make(TempBlob, InS, '8');
        Observer.Observe('temp8', One(InS, 'T'));
        Make(TempBlob, InS, '6');
        Observer.Observe('temp8then6', One(InS, 'T'));
        Make(TempBlob, InS2, 'W');
        Observer.Observe('tempW', One(InS2, 'T'));
        Make(TempBlob, InS2, '6');
        Observer.Observe('tempWthen6', One(InS2, 'T'));
        Make(TempBlob, InS3, 'D');
        Observer.Observe('tempD', One(InS3, 'T'));
        Make(TempBlob, InS3, '6');
        Observer.Observe('tempDthen6', One(InS3, 'T'));
        Observer.Expect('temp8', 'INVALID');
        Observer.Expect('temp8then6', 'INVALID');
        Observer.Expect('tempW', '3:101 214 120 ');
        Observer.Expect('tempWthen6', '2:54885 ');
        Observer.Expect('tempD', '3:101 180 120 ');
        Observer.Expect('tempDthen6', '2:54885 ');
        Observer.Verify();
    end;

    [Test]
    procedure ClearOfTheVariable()
    var
        Blob: Record "LT ISR Blob";
        InS: InStream;
    begin
        Put(Blob, '65D678');
        Make(Blob, InS, '8');
        Observer.Observe('before', One(InS, 'T'));
        Clear(InS);
        Make(Blob, InS, '6');
        Observer.Observe('afterClear', One(InS, 'T'));
        Observer.Expect('before', 'INVALID');
        Observer.Expect('afterClear', 'INVALID');
        Observer.Verify();
    end;

    [Test]
    procedure AssignmentToAnotherVariable()
    var
        Blob: Record "LT ISR Blob";
        InS5: InStream;
        InS6: InStream;
        InS7: InStream;
        InS8: InStream;
        InS9: InStream;
    begin
        Put(Blob, '65D678');
        Make(Blob, InS5, '8');
        Observer.Observe('source8', One(InS5, 'T'));
        InS6 := InS5;
        Make(Blob, InS6, '6');
        Observer.Observe('assignedCopyThen6', One(InS6, 'T'));
        Make(Blob, InS7, '8');
        Observer.Observe('target8', One(InS7, 'T'));
        Make(Blob, InS8, '6');
        InS7 := InS8;
        Observer.Observe('assignUnreadOverRead', One(InS7, 'T'));
        Make(Blob, InS7, '6');
        Observer.Observe('assignUnreadOverReadThenCreate', One(InS7, 'T'));
        Make(Blob, InS9, '6');
        InS9 := InS5;
        Make(Blob, InS9, '6');
        Observer.Observe('assignReadOverUnreadThenCreate', One(InS9, 'T'));
        Observer.Expect('source8', 'INVALID');
        Observer.Expect('assignedCopyThen6', '2:54885 ');
        Observer.Expect('target8', 'INVALID');
        Observer.Expect('assignUnreadOverRead', 'INVALID');
        Observer.Expect('assignUnreadOverReadThenCreate', 'INVALID');
        Observer.Expect('assignReadOverUnreadThenCreate', '2:54885 ');
        Observer.Verify();
    end;

    local procedure ByValCreate(InS: InStream; var Blob: Record "LT ISR Blob"): Text
    begin
        Make(Blob, InS, '6');
        exit(One(InS, 'T'));
    end;

    local procedure ByValRead(InS: InStream): Text
    begin
        exit(One(InS, 'T'));
    end;

    local procedure ByVarCreate(var InS: InStream; var Blob: Record "LT ISR Blob"): Text
    begin
        Make(Blob, InS, '6');
        exit(One(InS, 'T'));
    end;

    local procedure ByVarOnlyCreate(var Blob: Record "LT ISR Blob"; var InS: InStream)
    begin
        Make(Blob, InS, '6');
    end;

    [Test]
    procedure Parameters()
    var
        Blob: Record "LT ISR Blob";
        InS: InStream;
        InS2: InStream;
        InS3: InStream;
        InS4: InStream;
    begin
        Put(Blob, '65D678');
        Make(Blob, InS, '8');
        Observer.Observe('read8', One(InS, 'T'));
        Observer.Observe('byValueCreate6', ByValCreate(InS, Blob));
        Observer.Observe('byVarCreate6', ByVarCreate(InS, Blob));
        Make(Blob, InS2, '8');
        Observer.Observe('readByValueCallee', ByValRead(InS2));
        Make(Blob, InS2, '6');
        Observer.Observe('callerAfterByValueRead', One(InS2, 'T'));
        Make(Blob, InS3, '8');
        ByVarOnlyCreate(Blob, InS3);
        Observer.Observe('unreadThenByVarCreate', One(InS3, 'T'));
        Make(Blob, InS4, '6');
        Observer.Observe('read6', One(InS4, 'T'));
        Make(Blob, InS4, '8');
        Observer.Observe('read6then8', One(InS4, 'T'));
        Observer.Expect('read8', 'INVALID');
        Observer.Expect('byValueCreate6', 'INVALID');
        Observer.Expect('byVarCreate6', 'INVALID');
        Observer.Expect('readByValueCallee', 'INVALID');
        Observer.Expect('callerAfterByValueRead', 'INVALID');
        Observer.Expect('unreadThenByVarCreate', '2:54885 ');
        Observer.Expect('read6', '2:54885 ');
        Observer.Expect('read6then8', '3:54885 ');
        Observer.Verify();
    end;

    // The two tests below run in this order in one codeunit instance and use the same global variable.
    [Test]
    procedure GlobalVariable_1_ReadsUtf8()
    var
        Blob: Record "LT ISR Blob";
    begin
        Put(Blob, '65D678');
        Make(Blob, GlobalInS, '8');
        Observer.Observe('global8', One(GlobalInS, 'T'));
        Observer.Expect('global8', 'INVALID');
        Observer.Verify();
    end;

    [Test]
    procedure GlobalVariable_2_CreatesUtf16()
    var
        Blob: Record "LT ISR Blob";
    begin
        Put(Blob, '65D678');
        Make(Blob, GlobalInS, '6');
        Observer.Observe('globalNextTest6', One(GlobalInS, 'T'));
        Observer.Expect('globalNextTest6', 'INVALID');
        Observer.Verify();
    end;

    local procedure Lines(Hex: Text; E1: Text; E2: Text)
    var
        Blob: Record "LT ISR Blob";
        InS: InStream;
        R: Text;
        i: Integer;
    begin
        Put(Blob, Hex);
        Make(Blob, InS, E1);
        R := One(InS, 'T');
        Make(Blob, InS, E2);
        for i := 1 to 3 do
            R += '|' + One(InS, 'T');
        Observer.Observe(Hex + ' ' + E1 + E2, R);
    end;

    [Test]
    procedure LaterReadsAndByteOrderMarks()
    begin
        Lines('610A62', '8', '6');
        Lines('61000A006200', '6', '8');
        Lines('EFBBBF6162', '8', '6');
        Lines('EFBBBF6162', '6', '8');
        Lines('FFFE61006200', '8', '6');
        Lines('FFFE61006200', '6', '8');
        Lines('', '8', '6');
        Lines('410042', '8', '6');
        Lines('41', '6', '8');
        Lines('00D8', '6', '8');
        Lines('00D8', '8', '6');
        Lines('E9006800', '8', '6');
        Lines('E9006800', '6', '8');
        Observer.Expect('610A62 86', '1:97 |2:97 |2:98 |0:');
        Observer.Expect('61000A006200 68', '2:97 |1:97 |1:98 |0:');
        Observer.Expect('EFBBBF6162 86', '2:97 98 |INVALID|2:98 |0:');
        Observer.Expect('EFBBBF6162 68', '4:48111 25023 |6:48111 25023 |0:|0:');
        Observer.Expect('FFFE61006200 86', 'INVALID|INVALID|INVALID|2:97 ');
        Observer.Expect('FFFE61006200 68', '4:97 98 |3:25088 |0:|0:');
        Observer.Expect(' 86', '0:|0:|0:|0:');
        Observer.Expect('410042 86', '1:65 |2:65 |2:66 |0:');
        Observer.Expect('41 68', '0:|0:|0:|0:');
        Observer.Expect('00D8 68', '0:|0:|0:|0:');
        Observer.Expect('00D8 86', '0:|0:|0:|0:');
        Observer.Expect('E9006800 86', 'INVALID|INVALID|2:104 |0:');
        Observer.Expect('E9006800 68', '4:233 104 |3:233 104 |0:|0:');
        Observer.Verify();
    end;

    // The stream of the first or of a later read comes from HttpContent and not from a Blob field.
    [Test]
    procedure HttpContentStreams()
    var
        Blob: Record "LT ISR Blob";
        Content: HttpContent;
        Content2: HttpContent;
        Content3: HttpContent;
        InS: InStream;
        InS2: InStream;
        InS3: InStream;
    begin
        Put(Blob, '61006200');
        Make(Blob, InS, '6');
        Observer.Observe('blob6', One(InS, 'T'));
        Content.WriteFrom('abcd');
        Content.ReadAs(InS);
        Observer.Observe('blob6thenContent', One(InS, 'T'));
        Content2.WriteFrom('abcd');
        Content2.ReadAs(InS2);
        Observer.Observe('content', One(InS2, 'T'));
        Put(Blob, '65D678');
        Make(Blob, InS2, '6');
        Observer.Observe('contentThenBlob6', One(InS2, 'T'));
        Make(Blob, InS3, '8');
        Observer.Observe('blob8', One(InS3, 'T'));
        Content3.WriteFrom('abcd');
        Content3.ReadAs(InS3);
        Observer.Observe('blob8thenContent', One(InS3, 'T'));
        Make(Blob, InS3, '6');
        Observer.Observe('blob8thenContentThenBlob6', One(InS3, 'T'));
        Observer.Expect('blob6', '4:97 98 ');
        Observer.Expect('blob6thenContent', '4:97 98 99 100 ');
        Observer.Expect('content', '4:97 98 99 100 ');
        Observer.Expect('contentThenBlob6', '2:54885 ');
        Observer.Expect('blob8', 'INVALID');
        Observer.Expect('blob8thenContent', '4:97 98 99 100 ');
        Observer.Expect('blob8thenContentThenBlob6', 'INVALID');
        Observer.Verify();
    end;

    local procedure MakeOut(var Blob: Record "LT ISR Blob"; var OutS: OutStream; E: Text)
    begin
        case E of
            'D':
                Blob.Data.CreateOutStream(OutS);
            'M':
                Blob.Data.CreateOutStream(OutS, TextEncoding::MSDos);
            '8':
                Blob.Data.CreateOutStream(OutS, TextEncoding::UTF8);
            '6':
                Blob.Data.CreateOutStream(OutS, TextEncoding::UTF16);
            'W':
                Blob.Data.CreateOutStream(OutS, TextEncoding::Windows);
        end;
    end;

    local procedure OutChain(Seq: Text)
    var
        Blob: Record "LT ISR Blob";
        OutS: OutStream;
        InS: InStream;
        T: Text[2];
        B: Byte;
        N: Integer;
        R: Text;
        i: Integer;
    begin
        Clear(Blob);
        for i := 1 to StrLen(Seq) do
            MakeOut(Blob, OutS, CopyStr(Seq, i, 1));
        T := 'ex';
        T[2] := 233;
        OutS.WriteText(T);
        Blob.Data.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            N := B;
            R += Format(N) + ' ';
        end;
        Observer.Observe(Seq, R);
    end;

    [Test]
    procedure OutStreamCreatedAgain()
    var
        L: Text;
        i: Integer;
        j: Integer;
    begin
        L := 'DM86W';
        for i := 1 to 5 do
            for j := 1 to 5 do
                OutChain(CopyStr(L, i, 1) + CopyStr(L, j, 1));
        OutChain('866');
        OutChain('8W6');
        Observer.Expect('DD', '101 130 ');
        Observer.Expect('DM', '101 130 ');
        Observer.Expect('D8', '101 195 169 ');
        Observer.Expect('D6', '101 0 233 0 ');
        Observer.Expect('DW', '101 233 ');
        Observer.Expect('MD', '101 130 ');
        Observer.Expect('MM', '101 130 ');
        Observer.Expect('M8', '101 195 169 ');
        Observer.Expect('M6', '101 0 233 0 ');
        Observer.Expect('MW', '101 233 ');
        Observer.Expect('8D', '101 130 ');
        Observer.Expect('8M', '101 130 ');
        Observer.Expect('88', '101 195 169 ');
        Observer.Expect('86', '101 0 233 0 ');
        Observer.Expect('8W', '101 233 ');
        Observer.Expect('6D', '101 130 ');
        Observer.Expect('6M', '101 130 ');
        Observer.Expect('68', '101 195 169 ');
        Observer.Expect('66', '101 0 233 0 ');
        Observer.Expect('6W', '101 233 ');
        Observer.Expect('WD', '101 130 ');
        Observer.Expect('WM', '101 130 ');
        Observer.Expect('W8', '101 195 169 ');
        Observer.Expect('W6', '101 0 233 0 ');
        Observer.Expect('WW', '101 233 ');
        Observer.Expect('866', '101 0 233 0 ');
        Observer.Expect('8W6', '101 0 233 0 ');
        Observer.Verify();
    end;

    // One Blob, one variable. A letter D, 8, 6, M or W creates the stream again, P is ResetPosition, Q is Position := 3,
    // every other letter reads.
    local procedure Walk(Hex: Text; Steps: Text)
    var
        Blob: Record "LT ISR Blob";
        InS: InStream;
        Step: Text;
        R: Text;
        i: Integer;
    begin
        Put(Blob, Hex);
        for i := 1 to StrLen(Steps) do begin
            Step := CopyStr(Steps, i, 1);
            case Step of
                'D', '8', '6', 'M', 'W':
                    Make(Blob, InS, Step);
                'P':
                    InS.ResetPosition();
                'Q':
                    InS.Position := 3;
                else
                    R += One(InS, Step) + '|';
            end;
        end;
        Observer.Observe(Hex + ' ' + Steps, R);
    end;

    [Test]
    procedure ReadTextLengths()
    begin
        Walk('61626364', '8T62TT');
        Walk('61626364', '6T82TT');
        Walk('65CC8178', '826T');
        Walk('65CC8178', '8T69');
        Walk('41', '6T8T2');
        Walk('41', '6T8T9');
        Walk('6100', '8T62T');
        Observer.Expect('61626364 8T62TT', '4:97 98 99 100 |4:97 98 |4:99 100 |0:|');
        Observer.Expect('61626364 6T82TT', '4:25185 25699 |6:25185 25699 |0:|0:|');
        Observer.Expect('65CC8178 826T', '3:101 769 |6:101 769 120 |');
        Observer.Expect('65CC8178 8T69', '4:101 769 120 |6:101 769 120 |');
        Observer.Expect('41 6T8T2', '0:|0:|0:|');
        Observer.Expect('41 6T8T9', '0:|0:|0:|');
        Observer.Expect('6100 8T62T', '1:97 |2:97 |0:|');
        Observer.Verify();
    end;

    [Test]
    procedure PositionAfterARaisingRead()
    begin
        Walk('65D67878', '8T6GTE');
        Walk('65D67878', '8T6GE');
        Walk('65D67878', '8T6RTE');
        Walk('65D67878', '8T6NTE');
        Walk('6162E96364656667', '8T6GTE');
        Observer.Expect('65D67878 8T6GTE', 'INVALID|INVALID|2:120 |INVALID|');
        Observer.Expect('65D67878 8T6GE', 'INVALID|INVALID|120:|');
        Observer.Expect('65D67878 8T6RTE', 'INVALID|INVALID|2:120 |INVALID|');
        Observer.Expect('65D67878 8T6NTE', 'INVALID|INVALID|2:120 |INVALID|');
        Observer.Expect('6162E96364656667 8T6GTE', 'INVALID|INVALID|8:100 101 102 103 |INVALID|');
        Observer.Verify();
    end;

    [Test]
    procedure ReadIntoCode()
    begin
        Walk('65CC8178', '8K6T');
        Walk('65CC8178', '6K8T');
        Walk('65CC8178', '8J6T');
        Walk('65CC8178', '8T6K');
        Walk('65CC8178', '8T6J');
        Walk('65CC8178', '6T8K');
        Walk('2061622020', '8T6K');
        Walk('200061002000', '6T8K');
        Observer.Expect('65CC8178 8K6T', '5:69 769 88 |6:101 769 120 |');
        Observer.Expect('65CC8178 6K8T', '6:52325 30849 |6:52325 30849 |');
        Observer.Expect('65CC8178 8J6T', '5:69 769 88 |6:101 769 120 |');
        Observer.Expect('65CC8178 8T6K', '4:101 769 120 |8:69 769 88 |');
        Observer.Expect('65CC8178 8T6J', '4:101 769 120 |8:69 769 88 |');
        Observer.Expect('65CC8178 6T8K', '4:52325 30849 |7:52325 30849 |');
        Observer.Expect('2061622020 8T6K', '5:32 97 98 32 32 |6:65 66 |');
        Observer.Expect('200061002000 6T8K', '6:32 97 32 |2:65 |');
        Observer.Verify();
    end;

    [Test]
    procedure EarlierStreamMoved()
    begin
        Walk('65CC8178', '8TP6T');
        Walk('65CC8178', '8TQ6T');
        Walk('65CC8178', '6TP8T');
        Walk('65CC8178', '8P6T');
        Observer.Expect('65CC8178 8TP6T', '4:101 769 120 |6:101 769 120 |');
        Observer.Expect('65CC8178 8TQ6T', '4:101 769 120 |6:101 769 120 |');
        Observer.Expect('65CC8178 6TP8T', '4:52325 30849 |6:52325 30849 |');
        Observer.Expect('65CC8178 8P6T', '4:52325 30849 |');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFromTheMiddleOfACharacter()
    begin
        Walk('65CC8178', '8T6ET');
        Walk('65CC8178', '8T6EET');
        Walk('65CC8178', '8T6EEET');
        Walk('65CC8178', '6T8ET');
        Walk('65CC8178', '6T8EET');
        Walk('65CC8178', '8EET6T');
        Walk('65CC8178', '6ET8T');
        Walk('3DD800DE6100', '6T8EET');
        Walk('3DD800DE6100', '6T8ET');
        Observer.Expect('65CC8178 8T6ET', '4:101 769 120 |101:|4:769 120 |');
        Observer.Expect('65CC8178 8T6EET', '4:101 769 120 |101:|204:|INVALID|');
        Observer.Expect('65CC8178 8T6EEET', '4:101 769 120 |101:|204:|129:|2:120 |');
        Observer.Expect('65CC8178 6T8ET', '4:52325 30849 |101:|3:33228 |');
        Observer.Expect('65CC8178 6T8EET', '4:52325 30849 |101:|204:|3:30849 |');
        Observer.Expect('65CC8178 8EET6T', '101:|204:|INVALID|6:101 769 120 |');
        Observer.Expect('65CC8178 6ET8T', '101:|2:33228 |6:52325 30849 |');
        Observer.Expect('3DD800DE6100 6T8EET', '6:55357 56832 97 |61:|216:|INVALID|');
        Observer.Expect('3DD800DE6100 6T8ET', '6:55357 56832 97 |61:|5:216 25054 |');
        Observer.Verify();
    end;
}
