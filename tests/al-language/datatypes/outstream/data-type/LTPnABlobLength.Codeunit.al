// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/outstream/outstream-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 70087
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md row: Streams: Blob.Length of a Blob not loaded with CalcFields is the content length plus 6
// Facts: Blob.Length before and after CalcFields for stored sizes 0, 1, 2, 5, 100, 10000 and 100000 bytes
// BC versions: 29 (27 and 28 by CI)

codeunit 70093 "LT PnA Blob Length"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Measure(var Observer: Codeunit "Probe Observer"; N: Integer)
    var
        Rec: Record "LT PnA Blob";
        Got: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        Rec.DeleteAll();
        Rec.Code := 'K';
        if N > 0 then begin
            Rec.Data.CreateOutStream(OutS);
            OutS.WriteText(PadStr('', N, 'x'));
        end;
        Rec.Insert();
        Got.Get('K');
        Observer.Observe('unloaded-' + Format(N), Format(Got.Data.Length()) + '|' + Format(Got.Data.HasValue()));
        Got.CalcFields(Data);
        Observer.Observe('loaded-' + Format(N), Format(Got.Data.Length()) + '|' + Format(Got.Data.HasValue()));
        Rec.DeleteAll();
    end;

#if BC29PLUS
    [Test]
    procedure Length_ByStoredSize()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Measure(Observer, 0);
        Measure(Observer, 1);
        Measure(Observer, 2);
        Measure(Observer, 5);
        Measure(Observer, 100);
        Measure(Observer, 10000);
        Measure(Observer, 100000);
        Observer.Expect('unloaded-0', '0|No');
        Observer.Expect('loaded-0', '0|No');
        Observer.Expect('unloaded-1', '7|Yes');
        Observer.Expect('loaded-1', '1|Yes');
        Observer.Expect('unloaded-2', '8|Yes');
        Observer.Expect('loaded-2', '2|Yes');
        Observer.Expect('unloaded-5', '11|Yes');
        Observer.Expect('loaded-5', '5|Yes');
        Observer.Expect('unloaded-100', '10|Yes');
        Observer.Expect('loaded-100', '100|Yes');
        Observer.Expect('unloaded-10000', '31|Yes');
        Observer.Expect('loaded-10000', '10000|Yes');
        Observer.Expect('unloaded-100000', '118|Yes');
        Observer.Expect('loaded-100000', '100000|Yes');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure Length_InMemoryAndFindVariants()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        Got: Record "LT PnA Blob";
        Tmp: Record "LT PnA Blob" temporary;
        OutS: OutStream;
    begin
        Rec.DeleteAll();
        Rec.Code := 'K';
        Rec.Data.CreateOutStream(OutS);
        OutS.WriteText('hello');
        Observer.Observe('in-memory-before-insert', Format(Rec.Data.Length()));
        Rec.Insert();
        Observer.Observe('in-memory-after-insert', Format(Rec.Data.Length()));
        Got.FindFirst();
        Observer.Observe('findfirst-unloaded', Format(Got.Data.Length()));
        Got.SetAutoCalcFields(Data);
        Got.FindFirst();
        Observer.Observe('findfirst-autocalc', Format(Got.Data.Length()));
        Tmp.Code := 'T';
        Tmp.Data.CreateOutStream(OutS);
        OutS.WriteText('hello');
        Tmp.Insert();
        Tmp.Get('T');
        Observer.Observe('temporary-regot', Format(Tmp.Data.Length()));
        Rec.DeleteAll();
        Observer.Expect('in-memory-before-insert', '5');
        Observer.Expect('in-memory-after-insert', '5');
        Observer.Expect('findfirst-unloaded', '11');
        Observer.Expect('findfirst-autocalc', '5');
        Observer.Expect('temporary-regot', '5');
        Observer.Verify();
    end;

    // The stored size of a compressed Blob, by content. Blob.Length before CalcFields gives it.
    // Results: the stored size is 4 bytes plus the length of the content as a raw deflate stream at level 6. BC 27.5, 28.5 and 29.0 on Linux (CI)
    // gave the size that zlib-ng writes for all 46 contents. BC 27.5 and 28.5 on Windows stored the size of classic zlib for the
    // four contents that were measured there. By that library the size differs for 14 of the 46 (9 and not 11 for five times the same letter), so
    // those 14 tests run on BC 29 only (measured on Windows: SameLetter5, SameLetter1000, Xml600 and Xml3800). For the other 32 both libraries write the same size.
    // Observation: <Length before CalcFields>/<Length after CalcFields>/<HasValue before CalcFields>.

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat6_IsDeflatePlus4()
    // CLAIM: the stored size of 6 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEF');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '12/6/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat7_IsDeflatePlus4()
    // CLAIM: the stored size of 7 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFG');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '13/7/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat9_IsDeflatePlus4()
    // CLAIM: the stored size of 9 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHI');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '15/9/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat10_IsDeflatePlus4()
    // CLAIM: the stored size of 10 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHIJ');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '16/10/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat11_IsDeflatePlus4()
    // CLAIM: the stored size of 11 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHIJK');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '17/11/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat13_IsDeflatePlus4()
    // CLAIM: the stored size of 13 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHIJKLM');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '19/13/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat16_IsDeflatePlus4()
    // CLAIM: the stored size of 16 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHIJKLMNOP');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '22/16/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat20_IsDeflatePlus4()
    // CLAIM: the stored size of 20 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHIJKLMNOPQRST');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '26/20/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat24_IsDeflatePlus4()
    // CLAIM: the stored size of 24 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHIJKLMNOPQRSTUVWX');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '30/24/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat32_IsDeflatePlus4()
    // CLAIM: the stored size of 32 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdef');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '38/32/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat48_IsDeflatePlus4()
    // CLAIM: the stored size of 48 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuv');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '54/48/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_NoRepeat64_IsDeflatePlus4()
    // CLAIM: the stored size of 64 different characters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+-');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '70/64/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_RepeatOfTwo_IsDeflatePlus4()
    // CLAIM: the stored size of a text in which only two characters come back is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABxyAB');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '12/6/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_RepeatOfThreeNear_IsDeflatePlus4()
    // CLAIM: the stored size of a text in which three characters come back at distance 3 is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCABC');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '12/6/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_RepeatOfThreeAfterOther_IsDeflatePlus4()
    // CLAIM: the stored size of a text in which three characters come back at distance 8 is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCxyzuvABC');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '17/11/Yes');
        Observer.Verify();
    end;

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_RepeatOfFour_IsDeflatePlus4()
    // CLAIM: the stored size of a text in which four characters come back at distance 9 is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'ABCDxyzuvABCD');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '19/13/Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_Sentence23_IsDeflatePlus4()
    // CLAIM: the stored size of the 23 characters of an error text is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'This is a sample Error.');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '29/23/Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_Sentence23WithZeroByte_IsDeflatePlus4()
    // CLAIM: the stored size of the 23 characters of an error text written with OutStream.Write, which adds a zero byte is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        OutS.Write('This is a sample Error.');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '30/24/Yes');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure Blob_LengthBeforeCalcFields_CallStackText_IsDeflatePlus4()
    // CLAIM: the stored size of two lines of a call stack is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, CallStackText());
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '111/177/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_SameLetter3_IsDeflatePlus4()
    // CLAIM: the stored size of 3 times the same letter is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, PadStr('', 3, 'x'));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '9/3/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_SameLetter4_IsDeflatePlus4()
    // CLAIM: the stored size of 4 times the same letter is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, PadStr('', 4, 'x'));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '10/4/Yes');
        Observer.Verify();
    end;

#if BC29PLUS
    // Measured: BC 27.5 and 28.5 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_SameLetter5_IsDeflatePlus4()
    // CLAIM: the stored size of 5 times the same letter is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, PadStr('', 5, 'x'));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '11/5/Yes');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure Blob_LengthBeforeCalcFields_SameLetter6_IsDeflatePlus4()
    // CLAIM: the stored size of 6 times the same letter is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, PadStr('', 6, 'x'));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '9/6/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_SameLetter10_IsDeflatePlus4()
    // CLAIM: the stored size of 10 times the same letter is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, PadStr('', 10, 'x'));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '9/10/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_SameLetter258_IsDeflatePlus4()
    // CLAIM: the stored size of 258 times the same letter is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, PadStr('', 258, 'x'));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '10/258/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_SameLetter259_IsDeflatePlus4()
    // CLAIM: the stored size of 259 times the same letter is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, PadStr('', 259, 'x'));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '10/259/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_SameLetter260_IsDeflatePlus4()
    // CLAIM: the stored size of 260 times the same letter is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, PadStr('', 260, 'x'));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '9/260/Yes');
        Observer.Verify();
    end;

#if BC29PLUS
    // Measured: BC 27.5 and 28.5 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_SameLetter1000_IsDeflatePlus4()
    // CLAIM: the stored size of 1000 times the same letter is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, PadStr('', 1000, 'x'));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '16/1000/Yes');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure Blob_LengthBeforeCalcFields_Letters50_IsDeflatePlus4()
    // CLAIM: the stored size of 50 random-looking lower case letters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteLetters(OutS, 50);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '51/50/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_Letters100_IsDeflatePlus4()
    // CLAIM: the stored size of 100 random-looking lower case letters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteLetters(OutS, 100);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '81/100/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_Letters200_IsDeflatePlus4()
    // CLAIM: the stored size of 200 random-looking lower case letters is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteLetters(OutS, 200);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '141/200/Yes');
        Observer.Verify();
    end;

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_Letters400_IsDeflatePlus4()
    // CLAIM: the stored size of 400 random-looking lower case letters is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteLetters(OutS, 400);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '260/400/Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_Letters1000_IsDeflatePlus4()
    // CLAIM: the stored size of 1000 random-looking lower case letters is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteLetters(OutS, 1000);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '620/1000/Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_Letters4000_IsDeflatePlus4()
    // CLAIM: the stored size of 4000 random-looking lower case letters is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteLetters(OutS, 4000);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '2414/4000/Yes');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure Blob_LengthBeforeCalcFields_Bytes1_IsDeflatePlus4()
    // CLAIM: the stored size of 1 random-looking bytes is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteBytes(OutS, 1);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '7/1/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_Bytes8_IsDeflatePlus4()
    // CLAIM: the stored size of 8 random-looking bytes is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteBytes(OutS, 8);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '14/8/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_Bytes24_IsDeflatePlus4()
    // CLAIM: the stored size of 24 random-looking bytes is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteBytes(OutS, 24);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '31/24/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_Bytes100_IsDeflatePlus4()
    // CLAIM: the stored size of 100 random-looking bytes is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteBytes(OutS, 100);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '109/100/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_Bytes1000_IsDeflatePlus4()
    // CLAIM: the stored size of 1000 random-looking bytes is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteBytes(OutS, 1000);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '1009/1000/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_LengthBeforeCalcFields_Bytes40000_IsDeflatePlus4()
    // CLAIM: the stored size of 40000 random-looking bytes is 4 plus the length of the content as a raw deflate stream (level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteBytes(OutS, 40000);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '40019/40000/Yes');
        Observer.Verify();
    end;

#if BC29PLUS
    // Measured: BC 27.5 and 28.5 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_Xml600_IsDeflatePlus4()
    // CLAIM: the stored size of an XML text of about 600 characters is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, XmlText(600));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '133/615/Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    // Measured: BC 27.5 and 28.5 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_Xml3800_IsDeflatePlus4()
    // CLAIM: the stored size of an XML text of about 3800 characters is 4 plus the length of the content as a raw deflate stream (zlib-ng, level 6).
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, XmlText(3800));
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '277/3807/Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_WayModify_SameSizeAsInsert()
    // CLAIM: the stored size of a row inserted empty and then modified is the one a plain Insert of the same content gives.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Insert();
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'This is a sample Error.');
        Rec.Modify();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '29/23/Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_WayTwoWrites_SameSizeAsInsert()
    // CLAIM: the stored size of a content written in two parts to one stream is the one a plain Insert of the same content gives.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        OutS.WriteText('This is a ');
        OutS.WriteText('sample Error.');
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '29/23/Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_WayAssignedFromTemporary_SameSizeAsInsert()
    // CLAIM: the stored size of a Blob field assigned from a temporary record is the one a plain Insert of the same content gives.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        CopyFromTemporary(Rec);
        Rec.Insert();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '29/23/Yes');
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    // Not measured on Windows: by classic zlib, BC 27 and 28 on Windows store another size for this content than on Linux.
    [Test]
    procedure Blob_LengthBeforeCalcFields_WayRewrittenShorter_SameSizeAsInsert()
    // CLAIM: the stored size of a longer content that a Modify replaced is the one a plain Insert of the same content gives.
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PnA Blob";
        OutS: OutStream;
    begin
        InitRow(Rec);
        Rec.Data.CreateOutStream(OutS);
        WriteLetters(OutS, 400);
        Rec.Insert();
        Clear(Rec.Data);
        Rec.Data.CreateOutStream(OutS);
        WriteTextContent(OutS, 'This is a sample Error.');
        Rec.Modify();
        Observer.Observe('size', StoredSize());
        Observer.Expect('size', '29/23/Yes');
        Observer.Verify();
    end;
#endif

    local procedure InitRow(var Rec: Record "LT PnA Blob")
    begin
        Rec.DeleteAll();
        Clear(Rec);
        Rec.Code := 'K';
    end;

    // The row is read with a fresh variable and deleted.
    local procedure StoredSize() Result: Text
    var
        Got: Record "LT PnA Blob";
        Before: Integer;
        Has: Boolean;
    begin
        Got.Get('K');
        Before := Got.Data.Length();
        Has := Got.Data.HasValue();
        Got.CalcFields(Data);
        Result := Format(Before, 0, 9) + '/' + Format(Got.Data.Length(), 0, 9) + '/' + Format(Has);
        Got.DeleteAll();
    end;

    local procedure WriteTextContent(var OutS: OutStream; Content: Text)
    begin
        OutS.WriteText(Content);
    end;

    local procedure WriteLetters(var OutS: OutStream; N: Integer)
    var
        Tb: TextBuilder;
        Big: BigInteger;
        Letter: Integer;
        I: Integer;
    begin
        Big := 12345;
        for I := 1 to N do begin
            Big := (Big * 16807) mod 2147483647;
            Letter := Big mod 26;
            Tb.Append(CopyStr('abcdefghijklmnopqrstuvwxyz', Letter + 1, 1));
        end;
        OutS.WriteText(Tb.ToText());
    end;

    local procedure WriteBytes(var OutS: OutStream; N: Integer)
    var
        Big: BigInteger;
        Value: Integer;
        Single: Byte;
        I: Integer;
    begin
        Big := 12345;
        for I := 1 to N do begin
            Big := (Big * 16807) mod 2147483647;
            Value := Big mod 256;
            Single := Value;
            OutS.Write(Single);
        end;
    end;

#if BC29PLUS
    local procedure XmlText(Target: Integer): Text
    var
        Tb: TextBuilder;
        I: Integer;
    begin
        Tb.Append('<?xml version="1.0" encoding="utf-8"?><Import>');
        while Tb.Length() < Target - 9 do begin
            I += 1;
            Tb.Append('<Line><No>' + PadStr('', 5 - StrLen(Format(I)), '0') + Format(I) + '</No><Desc>Item description</Desc></Line>');
        end;
        Tb.Append('</Import>');
        exit(Tb.ToText());
    end;
#endif

    local procedure CallStackText(): Text
    begin
        exit('"ERR Tests"(CodeUnit 50100).CreateLog line 12 - My App by My Publisher version 1.0.0.0\' +
             '"ERR Tests"(CodeUnit 50100).OnRun(Trigger) line 3 - My App by My Publisher version 1.0.0.0');
    end;

#if BC29PLUS
    local procedure CopyFromTemporary(var Rec: Record "LT PnA Blob")
    var
        TempRow: Record "LT PnA Blob" temporary;
        OutS: OutStream;
    begin
        TempRow.Data.CreateOutStream(OutS);
        OutS.WriteText('This is a sample Error.');
        Rec.Data := TempRow.Data;
    end;
#endif
}
