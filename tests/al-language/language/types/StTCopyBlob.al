// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/library
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer", System Application codeunit "Temp Blob" and "Base64 Convert"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 74202 "LT StT CopyStream"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fresh(var Rec: Record "LT StT Rec")
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec.Id := 1;
        Rec.Insert();
    end;

    [Test]
    procedure CopyAllBytes()
    var
        Rec: Record "LT StT Rec";
        Rec2: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Out2: OutStream;
        Ins: InStream;
        Ins2: InStream;
        T: Text;
    begin
        Fresh(Rec);
        Rec2.Init();
        Rec2.Id := 2;
        Rec2.Insert();
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('copy me please');
        Rec.Modify();
        Rec.Data.CreateInStream(Ins);
        Rec2.Data.CreateOutStream(Out2);
        CopyStream(Out2, Ins);
        Rec2.Modify();
        Rec2.CalcFields(Data);
        Observer.Observe('len', Format(Rec2.Data.Length()));
        Observer.Observe('source-eos', Format(Ins.EOS()));
        Rec2.Data.CreateInStream(Ins2);
        Ins2.ReadText(T);
        Observer.Observe('text', T);
        Observer.Expect('len', '14');
        Observer.Expect('source-eos', 'Yes');
        Observer.Expect('text', 'copy me please');
        Observer.Verify();
    end;

    [Test]
    procedure CopyWithLength()
    var
        Rec: Record "LT StT Rec";
        Rec2: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Out2: OutStream;
        Ins: InStream;
        Ins2: InStream;
        T: Text;
        Copied: Boolean;
    begin
        Fresh(Rec);
        Rec2.Init();
        Rec2.Id := 2;
        Rec2.Insert();
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('0123456789');
        Rec.Modify();
        Rec.Data.CreateInStream(Ins);
        Rec2.Data.CreateOutStream(Out2);
        Copied := CopyStream(Out2, Ins, 4);
        Observer.Observe('copied', Format(Copied));
        Observer.Observe('source-pos', Format(Ins.Position()));
        Observer.Observe('source-eos', Format(Ins.EOS()));
        Copied := CopyStream(Out2, Ins, 100);
        Observer.Observe('copied-rest', Format(Copied));
        Observer.Observe('source-eos-after', Format(Ins.EOS()));
        Rec2.Modify();
        Rec2.Data.CreateInStream(Ins2);
        Ins2.ReadText(T);
        Observer.Observe('text', T);
        Observer.Expect('copied', 'Yes');
        Observer.Expect('source-pos', '5');
        Observer.Expect('source-eos', 'No');
        Observer.Expect('copied-rest', 'No');
        Observer.Expect('source-eos-after', 'No');
        Observer.Expect('text', '0123456789');
        Observer.Verify();
    end;

    [Test]
    procedure CopyZeroAndNegativeLength()
    var
        Rec: Record "LT StT Rec";
        Rec2: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Out2: OutStream;
        Ins: InStream;
        Copied: Boolean;
    begin
        Fresh(Rec);
        Rec2.Init();
        Rec2.Id := 2;
        Rec2.Insert();
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('abcdef');
        Rec.Modify();
        Rec.Data.CreateInStream(Ins);
        Rec2.Data.CreateOutStream(Out2);
        Copied := CopyStream(Out2, Ins, 0);
        Observer.Observe('copied0', Format(Copied));
        Observer.Observe('pos0', Format(Ins.Position()));
        Copied := CopyStream(Out2, Ins, -1);
        Observer.Observe('negative', 'no error');
        Observer.Expect('copied0', 'Yes');
        Observer.Expect('pos0', '1');
        Observer.Expect('negative', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFromEmpty()
    var
        Rec: Record "LT StT Rec";
        Rec2: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        Out2: OutStream;
        Ins: InStream;
        Copied: Boolean;
    begin
        Fresh(Rec);
        Rec2.Init();
        Rec2.Id := 2;
        Rec2.Insert();
        Rec.Data.CreateInStream(Ins);
        Rec2.Data.CreateOutStream(Out2);
        Copied := CopyStream(Out2, Ins, 5);
        Observer.Observe('copied', Format(Copied));
        CopyStream(Out2, Ins);
        Rec2.Modify();
        Rec2.CalcFields(Data);
        Observer.Observe('len', Format(Rec2.Data.Length()));
        Observer.Observe('has', Format(Rec2.Data.HasValue()));
        Observer.Expect('copied', 'No');
        Observer.Expect('len', '0');
        Observer.Expect('has', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFromMidPosition()
    var
        Rec: Record "LT StT Rec";
        Rec2: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Out2: OutStream;
        Ins: InStream;
        Ins2: InStream;
        Part: Text;
        T: Text;
    begin
        Fresh(Rec);
        Rec2.Init();
        Rec2.Id := 2;
        Rec2.Insert();
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('abcdefghij');
        Rec.Modify();
        Rec.Data.CreateInStream(Ins);
        Ins.ReadText(Part, 3);
        Rec2.Data.CreateOutStream(Out2);
        CopyStream(Out2, Ins);
        Rec2.Modify();
        Rec2.Data.CreateInStream(Ins2);
        Ins2.ReadText(T);
        Observer.Observe('text', T);
        Ins.ResetPosition();
        Rec2.Data.CreateOutStream(Out2);
        CopyStream(Out2, Ins, 2);
        Rec2.Modify();
        Rec2.Data.CreateInStream(Ins2);
        Ins2.ReadText(T);
        Observer.Observe('text-after-reset', T);
        Observer.Expect('text', 'defghij');
        Observer.Expect('text-after-reset', 'abfghij');
        Observer.Verify();
    end;

    [Test]
    procedure CopyAppendsToOutStream()
    var
        Rec: Record "LT StT Rec";
        Rec2: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Out2: OutStream;
        Ins: InStream;
        Ins2: InStream;
        T: Text;
    begin
        Fresh(Rec);
        Rec2.Init();
        Rec2.Id := 2;
        Rec2.Insert();
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('B');
        Rec.Modify();
        Rec.Data.CreateInStream(Ins);
        Rec2.Data.CreateOutStream(Out2);
        Out2.WriteText('A');
        CopyStream(Out2, Ins);
        Out2.WriteText('C');
        Rec2.Modify();
        Rec2.Data.CreateInStream(Ins2);
        Ins2.ReadText(T);
        Observer.Observe('text', T);
        Observer.Expect('text', 'ABC');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlobBasics()
    var
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Observer.Observe('empty-has', Format(TempBlob.HasValue()));
        Observer.Observe('empty-len', Format(TempBlob.Length()));
        TempBlob.CreateOutStream(Out);
        Out.WriteText('temp data');
        Observer.Observe('has', Format(TempBlob.HasValue()));
        Observer.Observe('len', Format(TempBlob.Length()));
        TempBlob.CreateInStream(Ins);
        Ins.ReadText(T);
        Observer.Observe('text', T);
        Observer.Observe('eos', Format(Ins.EOS()));
        Observer.Expect('empty-has', 'No');
        Observer.Expect('empty-len', '0');
        Observer.Expect('has', 'Yes');
        Observer.Expect('len', '9');
        Observer.Expect('text', 'temp data');
        Observer.Expect('eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlobEncodings()
    var
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        T := 'a';
        T[2] := 228;
        T[3] := 8364;
        TempBlob.CreateOutStream(Out, TextEncoding::UTF8);
        Out.WriteText(T);
        Observer.Observe('utf8', Format(TempBlob.Length()));
        TempBlob.CreateOutStream(Out, TextEncoding::UTF16);
        Out.WriteText(T);
        Observer.Observe('utf16', Format(TempBlob.Length()));
        TempBlob.CreateOutStream(Out, TextEncoding::Windows);
        Out.WriteText(T);
        Observer.Observe('windows', Format(TempBlob.Length()));
        TempBlob.CreateOutStream(Out, TextEncoding::MSDos);
        Out.WriteText(T);
        Observer.Observe('msdos', Format(TempBlob.Length()));
        TempBlob.CreateInStream(Ins, TextEncoding::MSDos);
        Ins.ReadText(T);
        Observer.Observe('msdos-read-len', Format(StrLen(T)));
        Observer.Expect('utf8', '6');
        Observer.Expect('utf16', '6');
        Observer.Expect('windows', '6');
        Observer.Expect('msdos', '6');
        Observer.Expect('msdos-read-len', '3');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlobRecreateOutStreamTruncates()
    var
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
    begin
        TempBlob.CreateOutStream(Out);
        Out.WriteText('long long long');
        Observer.Observe('len1', Format(TempBlob.Length()));
        TempBlob.CreateOutStream(Out);
        Out.WriteText('s');
        Observer.Observe('len2', Format(TempBlob.Length()));
        TempBlob.CreateOutStream(Out);
        Observer.Observe('len3', Format(TempBlob.Length()));
        Observer.Observe('has3', Format(TempBlob.HasValue()));
        Observer.Expect('len1', '14');
        Observer.Expect('len2', '14');
        Observer.Expect('len3', '14');
        Observer.Expect('has3', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlobFromAndToRecord()
    var
        TempBlob: Codeunit "Temp Blob";
        TempBlob2: Codeunit "Temp Blob";
        Rec: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Fresh(Rec);
        TempBlob.CreateOutStream(Out);
        Out.WriteText('into field');
        RecRef.GetTable(Rec);
        TempBlob.ToRecordRef(RecRef, Rec.FieldNo(Data));
        RecRef.Modify();
        RecRef.SetTable(Rec);
        Rec.CalcFields(Data);
        Observer.Observe('field-len', Format(Rec.Data.Length()));
        TempBlob2.FromRecordRef(RecRef, Rec.FieldNo(Data));
        Observer.Observe('from-len', Format(TempBlob2.Length()));
        TempBlob2.CreateInStream(Ins);
        Ins.ReadText(T);
        Observer.Observe('from-text', T);
        Observer.Expect('field-len', '10');
        Observer.Expect('from-len', '10');
        Observer.Expect('from-text', 'into field');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlobFromFieldRef()
    var
        TempBlob: Codeunit "Temp Blob";
        Rec: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('from fieldref');
        Rec.Modify();
        RecRef.GetTable(Rec);
        FldRef := RecRef.Field(Rec.FieldNo(Data));
        FldRef.CalcField();
        TempBlob.FromFieldRef(FldRef);
        Observer.Observe('len', Format(TempBlob.Length()));
        TempBlob.CreateInStream(Ins);
        Ins.ReadText(T);
        Observer.Observe('text', T);
        Observer.Expect('len', '13');
        Observer.Expect('text', 'from fieldref');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlobDuplicate()
    var
        TempBlob: Codeunit "Temp Blob";
        TempBlob2: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Out.WriteText('original');
        TempBlob2 := TempBlob;
        Observer.Observe('copy-len', Format(TempBlob2.Length()));
        TempBlob.CreateOutStream(Out);
        Out.WriteText('changed');
        Observer.Observe('copy-len-after', Format(TempBlob2.Length()));
        TempBlob2.CreateInStream(Ins);
        Ins.ReadText(T);
        Observer.Observe('copy-text', T);
        Observer.Expect('copy-len', '8');
        Observer.Expect('copy-len-after', '8');
        Observer.Expect('copy-text', 'changedl');
        Observer.Verify();
    end;

    [Test]
    procedure Base64TextRoundTrip()
    var
        Base64: Codeunit "Base64 Convert";
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        Observer.Observe('empty', Base64.ToBase64(''));
        Observer.Observe('a', Base64.ToBase64('a'));
        Observer.Observe('ab', Base64.ToBase64('ab'));
        Observer.Observe('abc', Base64.ToBase64('abc'));
        Observer.Observe('abcd', Base64.ToBase64('abcd'));
        Observer.Observe('hello', Base64.ToBase64('Hello, World!'));
        T[1] := 228;
        T[2] := 8364;
        Observer.Observe('nonascii', Base64.ToBase64(T));
        Observer.Observe('nonascii-back', Format(StrLen(Base64.FromBase64(Base64.ToBase64(T)))));
        Observer.Observe('from-hello', Base64.FromBase64('SGVsbG8sIFdvcmxkIQ=='));
        Observer.Observe('from-empty', Base64.FromBase64(''));
        Observer.Expect('empty', '');
        Observer.Expect('a', 'YQ==');
        Observer.Expect('ab', 'YWI=');
        Observer.Expect('abc', 'YWJj');
        Observer.Expect('abcd', 'YWJjZA==');
        Observer.Expect('hello', 'SGVsbG8sIFdvcmxkIQ==');
        Observer.Expect('nonascii', 'w6Tigqw=');
        Observer.Expect('nonascii-back', '2');
        Observer.Expect('from-hello', 'Hello, World!');
        Observer.Expect('from-empty', '');
        Observer.Verify();
    end;

    [Test]
    procedure Base64Encodings()
    var
        Base64: Codeunit "Base64 Convert";
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        T[1] := 228;
        T[2] := 8364;
        Observer.Observe('utf8', Base64.ToBase64(T, TextEncoding::UTF8));
        Observer.Observe('utf16', Base64.ToBase64(T, TextEncoding::UTF16));
        Observer.Observe('windows', Base64.ToBase64(T, TextEncoding::Windows));
        Observer.Observe('msdos', Base64.ToBase64(T, TextEncoding::MSDos));
        Observer.Observe('utf16-back', Format(StrLen(Base64.FromBase64(Base64.ToBase64(T, TextEncoding::UTF16), TextEncoding::UTF16))));
        Observer.Observe('windows-back', Format(StrLen(Base64.FromBase64(Base64.ToBase64(T, TextEncoding::Windows), TextEncoding::Windows))));
        Observer.Expect('utf8', 'w6Tigqw=');
        Observer.Expect('utf16', '5ACsIA==');
#if BC28PLUS
        Observer.Expect('windows', '5IA=');
#else
        Observer.Expect('windows', 'w6Tigqw=');
#endif
#if BC28PLUS
        Observer.Expect('msdos', '5IA=');
#else
        Observer.Expect('msdos', 'w6Tigqw=');
#endif
        Observer.Expect('utf16-back', '2');
#if BC28PLUS
        Observer.Expect('windows-back', '2');
#else
        Observer.Expect('windows-back', '5');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Base64Url()
    var
        Base64: Codeunit "Base64 Convert";
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        T[1] := 251;
        T[2] := 255;
        T[3] := 190;
        Observer.Observe('std', Base64.ToBase64(T, TextEncoding::Windows));
        Observer.Observe('url', Base64.ToBase64Url(T));
        Observer.Observe('url-abc', Base64.ToBase64Url('abc?>>'));
        Observer.Observe('std-abc', Base64.ToBase64('abc?>>'));
#if BC28PLUS
        Observer.Expect('std', '+/++');
#else
        Observer.Expect('std', 'w7vDv8K+');
#endif
        Observer.Expect('url', 'w7vDv8K-');
        Observer.Expect('url-abc', 'YWJjPz4-');
        Observer.Expect('std-abc', 'YWJjPz4+');
        Observer.Verify();
    end;

    [Test]
    procedure Base64UrlAlphabetToStandardDecode()
    var
        Base64: Codeunit "Base64 Convert";
        Observer: Codeunit "Probe Observer";
    begin
        // a url-safe string given to the standard decoder: observation only (the pipeline turns a raise into a no-error fix)
        asserterror Observer.Observe('decoded', Base64.FromBase64('YWJjPz4-'));
        Observer.Observe('af425', Format(StrPos(GetLastErrorText(), 'The input is not a valid Base-64 string') > 0));
        ClearLastError();
        Observer.Expect('af425', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Base64UrlAlphabetRoundTrip()
    var
        Base64: Codeunit "Base64 Convert";
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Observer.Observe('decoded', Base64.FromBase64(Base64.ToBase64Url('abc?>>')));
        Observer.Observe('af436', Format(StrPos(GetLastErrorText(), 'The input is not a valid Base-64 string') > 0));
        ClearLastError();
        Observer.Expect('af436', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Base64InvalidInput()
    var
        Base64: Codeunit "Base64 Convert";
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        asserterror T := Base64.FromBase64('abc');
        Observer.Observe('bad-length', Format(StrPos(GetLastErrorText(), 'The input is not a valid Base-64 string') > 0));
        ClearLastError();
        asserterror T := Base64.FromBase64('!!!!');
        Observer.Observe('bad-chars', Format(StrPos(GetLastErrorText(), 'The input is not a valid Base-64 string') > 0));
        ClearLastError();
        T := Base64.FromBase64('YW Jj');
        Observer.Observe('space', 'no error');
        asserterror T := Base64.FromBase64('YQ=');
        Observer.Observe('short-pad', Format(StrPos(GetLastErrorText(), 'The input is not a valid Base-64 string') > 0));
        ClearLastError();
        T := Base64.FromBase64('YQ==');
        Observer.Observe('ok-pad', T);
        Observer.Expect('bad-length', 'Yes');
        Observer.Expect('bad-chars', 'Yes');
        Observer.Expect('space', 'no error');
        Observer.Expect('short-pad', 'Yes');
        Observer.Expect('ok-pad', 'a');
        Observer.Verify();
    end;

    [Test]
    procedure Base64Streams()
    var
        Base64: Codeunit "Base64 Convert";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Out.WriteText('stream content');
        TempBlob.CreateInStream(Ins);
        T := Base64.ToBase64(Ins);
        Observer.Observe('b64', T);
        Clear(TempBlob);
        TempBlob.CreateOutStream(Out);
        Base64.FromBase64(T, Out);
        Observer.Observe('len', Format(TempBlob.Length()));
        TempBlob.CreateInStream(Ins);
        Ins.ReadText(T);
        Observer.Observe('text', T);
        Observer.Expect('b64', 'c3RyZWFtIGNvbnRlbnQ=');
        Observer.Expect('len', '14');
        Observer.Expect('text', 'stream content');
        Observer.Verify();
    end;

    [Test]
    procedure Base64EmptyStream()
    var
        Base64: Codeunit "Base64 Convert";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
    begin
        TempBlob.CreateInStream(Ins);
        Observer.Observe('empty', Base64.ToBase64(Ins));
        TempBlob.CreateOutStream(Out);
        Base64.FromBase64('', Out);
        Observer.Observe('len', Format(TempBlob.Length()));
        Observer.Expect('empty', '');
        Observer.Expect('len', '0');
        Observer.Verify();
    end;

    // Writer SN (2026-10-25, runtime hand-off refuse-json-streams "CopyStream count beyond what is left / negative count"):
    // return value, source position/EOS and what reaches the target for counts equal to, one beyond and far beyond what is left, and negative counts.
    local procedure CopyCount(var Observer: Codeunit "Probe Observer"; Name: Text; Source: Text; Skip: Integer; Count: Integer)
    var
        Rec: Record "LT StT Rec";
        Rec2: Record "LT StT Rec";
        Out: OutStream;
        Out2: OutStream;
        Ins: InStream;
        Ins2: InStream;
        T: Text;
        Skipped: Text;
    begin
        Fresh(Rec);
        Rec2.Init();
        Rec2.Id := 2;
        Rec2.Insert();
        Rec.Data.CreateOutStream(Out);
        Out.WriteText(Source);
        Rec.Modify();
        Rec.Data.CreateInStream(Ins);
        if Skip > 0 then
            Ins.ReadText(Skipped, Skip);
        Rec2.Data.CreateOutStream(Out2);
        Observer.Observe(Name + '-copied', Format(CopyStream(Out2, Ins, Count)));
        Observer.Observe(Name + '-pos', Format(Ins.Position()));
        Observer.Observe(Name + '-eos', Format(Ins.EOS()));
        Rec2.Modify();
        Rec2.Data.CreateInStream(Ins2);
        Ins2.ReadText(T);
        Observer.Observe(Name + '-text', T);
    end;

    [Test]
    procedure CopyCountAgainstWhatIsLeft()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyCount(Observer, 'exact', 'abcdef', 0, 6);
        CopyCount(Observer, 'one-more', 'abcdef', 0, 7);
        CopyCount(Observer, 'far-more', 'abcdef', 0, 100);
        CopyCount(Observer, 'rest-exact', 'abcdef', 2, 4);
        CopyCount(Observer, 'rest-more', 'abcdef', 2, 5);
        Observer.Expect('exact-copied', 'Yes');
        Observer.Expect('exact-pos', '7');
        Observer.Expect('exact-eos', 'Yes');
        Observer.Expect('exact-text', 'abcdef');
        Observer.Expect('one-more-copied', 'No');
        Observer.Expect('one-more-pos', '1');
        Observer.Expect('one-more-eos', 'No');
        Observer.Expect('one-more-text', 'abcdef');
        Observer.Expect('far-more-copied', 'No');
        Observer.Expect('far-more-pos', '1');
        Observer.Expect('far-more-eos', 'No');
        Observer.Expect('far-more-text', 'abcdef');
        Observer.Expect('rest-exact-copied', 'Yes');
        Observer.Expect('rest-exact-pos', '7');
        Observer.Expect('rest-exact-eos', 'Yes');
        Observer.Expect('rest-exact-text', 'cdef');
        Observer.Expect('rest-more-copied', 'No');
        Observer.Expect('rest-more-pos', '3');
        Observer.Expect('rest-more-eos', 'No');
        Observer.Expect('rest-more-text', 'cdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyNegativeCount()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyCount(Observer, 'minus-one', 'abcdef', 0, -1);
        CopyCount(Observer, 'minus-five', 'abcdef', 0, -5);
        CopyCount(Observer, 'minus-one-after-skip', 'abcdef', 2, -1);
        Observer.Expect('minus-one-copied', 'No');
        Observer.Expect('minus-one-pos', '1');
        Observer.Expect('minus-one-eos', 'No');
        Observer.Expect('minus-one-text', '');
        Observer.Expect('minus-five-copied', 'No');
        Observer.Expect('minus-five-pos', '1');
        Observer.Expect('minus-five-eos', 'No');
        Observer.Expect('minus-five-text', '');
        Observer.Expect('minus-one-after-skip-copied', 'No');
        Observer.Expect('minus-one-after-skip-pos', '3');
        Observer.Expect('minus-one-after-skip-eos', 'No');
        Observer.Expect('minus-one-after-skip-text', '');
        Observer.Verify();
    end;

    // CopyStream into a new OutStream of a Blob that already holds 16 characters. A copy without a byte count cuts the Blob at the end of
    // the copied bytes, also when nothing is left to copy. A copy with a byte count, like WriteText, writes over the first bytes and keeps
    // the rest. The rest of a stored or temporary row that was read without CalcFields is gone in both cases, and stays after a
    // copy with a count of 0 or a negative count. Each OutStream of a Blob has its own position. What an InStream created before the copy reads beyond the
    // new end is not asserted: it was the old bytes, and random ones or an error past the old end. Measured on a local BC 28.5 in a standalone app with the same tests; the corpus CI
    // checks the other versions.
    // Target kinds: temp = codeunit Temp Blob, row = stored row after Get and CalcFields, tmp = temporary row after Get and CalcFields,
    // mem = record variable never inserted, get = stored row after Get without CalcFields, mod = stored row after Modify in the same
    // variable, tget = temporary row after Get without CalcFields.
    local procedure CreateOut(Kind: Integer; var Target: Codeunit "Temp Blob"; var Row: Record "LT StT Rec"; var TempRow: Record "LT StT Rec" temporary; var Mem: Record "LT StT Rec"; var Other: Record "LT StT Rec"; var Out: OutStream)
    begin
        case Kind of
            1: Target.CreateOutStream(Out);
            2: Row.Data.CreateOutStream(Out);
            3: TempRow.Data.CreateOutStream(Out);
            4: Mem.Data.CreateOutStream(Out);
            5, 6: Other.Data.CreateOutStream(Out);
            7: TempRow.Data.CreateOutStream(Out);
        end;
    end;

    local procedure CreateIn(Kind: Integer; var Target: Codeunit "Temp Blob"; var Row: Record "LT StT Rec"; var TempRow: Record "LT StT Rec" temporary; var Mem: Record "LT StT Rec"; var Other: Record "LT StT Rec"; var Ins: InStream)
    begin
        case Kind of
            1: Target.CreateInStream(Ins);
            2: Row.Data.CreateInStream(Ins);
            3: TempRow.Data.CreateInStream(Ins);
            4: Mem.Data.CreateInStream(Ins);
            5, 6: Other.Data.CreateInStream(Ins);
            7: TempRow.Data.CreateInStream(Ins);
        end;
    end;

    local procedure KindName(Kind: Integer): Text
    begin
        case Kind of
            1: exit('temp-');
            2: exit('row-');
            3: exit('tmp-');
            4: exit('mem-');
            5: exit('get-');
            6: exit('mod-');
            7: exit('tget-');
        end;
    end;

    local procedure CopyIt(var Out: OutStream; var Ins: InStream)
    begin
        CopyStream(Out, Ins);
    end;

    local procedure CopyOverContent(var Observer: Codeunit "Probe Observer"; Kind: Integer; Shape: Integer)
    var
        Row: Record "LT StT Rec";
        TempRow: Record "LT StT Rec" temporary;
        Mem: Record "LT StT Rec";
        Other: Record "LT StT Rec";
        Target: Codeunit "Temp Blob";
        Source: Codeunit "Temp Blob";
        Empty: Codeunit "Temp Blob";
        Out: OutStream;
        Out2: OutStream;
        SourceOut: OutStream;
        Ins: InStream;
        Before: InStream;
        Name: Text;
        Part: Text;
    begin
        Name := KindName(Kind);
        Fresh(Row);
        Other.Init();
        Other.Id := 2;
        Other.Insert();
        TempRow.Id := 1;
        TempRow.Insert();
        CreateOut(Kind, Target, Row, TempRow, Mem, Other, Out);
        Out.WriteText('0123456789abcdef');
        case Kind of
            2:
                begin
                    Row.Modify();
                    Row.Get(1);
                    Row.CalcFields(Data);
                end;
            3:
                begin
                    TempRow.Modify();
                    TempRow.Get(1);
                    TempRow.CalcFields(Data);
                end;
            5:
                begin
                    Other.Modify();
                    Other.Get(2);
                end;
            6:
                Other.Modify();
            7:
                begin
                    TempRow.Modify();
                    TempRow.Get(1);
                end;
        end;
        Source.CreateOutStream(SourceOut);
        SourceOut.WriteText('XYZ');
        Source.CreateInStream(Ins);
        CreateOut(Kind, Target, Row, TempRow, Mem, Other, Out);
        case Shape of
            1: // CopyOverContent_Whole
                CopyStream(Out, Ins);
            2: // CopyOverContent_Whole_ResultUsed
                Observer.Observe(Name + 'copied', Format(CopyStream(Out, Ins)));
            3: // CopyOverContent_Count2Of3
                CopyStream(Out, Ins, 2);
            4: // CopyOverContent_Count2Of3_ResultUsed
                Observer.Observe(Name + 'copied', Format(CopyStream(Out, Ins, 2)));
            5: // CopyOverContent_CountIsAll
                CopyStream(Out, Ins, 3);
            6: // CopyOverContent_Count0
                Observer.Observe(Name + 'copied', Format(CopyStream(Out, Ins, 0)));
            7: // CopyOverContent_CountBeyond_ResultUsed
                Observer.Observe(Name + 'copied', Format(CopyStream(Out, Ins, 100)));
            8: // CopyOverContent_CountNegative_ResultUsed
                Observer.Observe(Name + 'copied', Format(CopyStream(Out, Ins, -1)));
            9: // CopyOverContent_SourceRead1
                begin
                    Ins.ReadText(Part, 1);
                    CopyStream(Out, Ins);
                end;
            10: // CopyOverContent_SourceDrained
                begin
                    Ins.ReadText(Part);
                    CopyStream(Out, Ins);
                end;
            11: // CopyOverContent_SourceEmpty
                begin
                    Empty.CreateInStream(Ins);
                    CopyStream(Out, Ins);
                end;
            12: // CopyOverContent_SourceEmptied
                begin
                    Clear(Source);
                    Source.CreateInStream(Ins);
                    CopyStream(Out, Ins);
                end;
            13: // CopyOverContent_AfterWriteText
                begin
                    Out.WriteText('12');
                    CopyStream(Out, Ins);
                end;
            14: // CopyOverContent_AfterEmptyWriteText
                begin
                    Out.WriteText('');
                    CopyStream(Out, Ins);
                end;
            15: // CopyOverContent_ThenWriteText
                begin
                    CopyStream(Out, Ins);
                    Out.WriteText('12');
                end;
            16: // CopyOverContent_ThenEmptyWriteText
                begin
                    CopyStream(Out, Ins);
                    Out.WriteText('');
                end;
            17: // CopyOverContent_Twice
                begin
                    CopyStream(Out, Ins);
                    Source.CreateInStream(Ins);
                    CopyStream(Out, Ins);
                end;
            18: // CopyOverContent_TwiceDrained
                begin
                    CopyStream(Out, Ins);
                    CopyStream(Out, Ins);
                end;
            19: // CopyOverContent_CountThenWhole
                begin
                    CopyStream(Out, Ins, 2);
                    CopyStream(Out, Ins);
                end;
            20: // CopyOverContent_WholeThenCount
                begin
                    CopyStream(Out, Ins);
                    Source.CreateInStream(Ins);
                    CopyStream(Out, Ins, 2);
                end;
            21: // CopyOverContent_WriteText_Twice
                begin
                    Out.WriteText('12');
                    CopyStream(Out, Ins);
                    Source.CreateInStream(Ins);
                    CopyStream(Out, Ins);
                end;
            22: // CopyOverContent_EqualLength
                begin
                    Source.CreateOutStream(SourceOut);
                    SourceOut.WriteText('ABCDEFGHIJKLMNOP');
                    Source.CreateInStream(Ins);
                    CopyStream(Out, Ins);
                end;
            23: // CopyOverContent_OneShorter
                begin
                    Source.CreateOutStream(SourceOut);
                    SourceOut.WriteText('ABCDEFGHIJKLMNO');
                    Source.CreateInStream(Ins);
                    CopyStream(Out, Ins);
                end;
            24: // CopyOverContent_Longer
                begin
                    Source.CreateOutStream(SourceOut);
                    SourceOut.WriteText('ABCDEFGHIJKLMNOPQR');
                    Source.CreateInStream(Ins);
                    CopyStream(Out, Ins);
                end;
            25: // CopyOverContent_PassedByVar
                CopyIt(Out, Ins);
            26: // CopyOverContent_OtherOutStreamWrote
                begin
                    CreateOut(Kind, Target, Row, TempRow, Mem, Other, Out2);
                    Out2.WriteText('12345');
                    CopyStream(Out, Ins);
                end;
            27: // CopyOverContent_OtherOutStreamWritesAfter
                begin
                    CreateOut(Kind, Target, Row, TempRow, Mem, Other, Out2);
                    CopyStream(Out, Ins);
                    Out2.WriteText('12345');
                end;
            28: // CopyOverContent_InStreamMadeBefore_Read5
                begin
                    CreateIn(Kind, Target, Row, TempRow, Mem, Other, Before);
                    Before.ReadText(Part, 5);
                    CopyStream(Out, Ins);
                    Observer.Observe(Name + 'before-pos', Format(Before.Position()));
                    Observer.Observe(Name + 'before-eos', Format(Before.EOS()));
                end;
            29: // CopyOverContent_InStreamMadeBefore_Read2
                begin
                    CreateIn(Kind, Target, Row, TempRow, Mem, Other, Before);
                    Before.ReadText(Part, 2);
                    CopyStream(Out, Ins);
                    Part := '';
                    Before.ReadText(Part);
                    Observer.Observe(Name + 'before-rest', Part);
                end;
            30: // CopyOverContent_InStreamMadeBefore_Unread
                begin
                    CreateIn(Kind, Target, Row, TempRow, Mem, Other, Before);
                    CopyStream(Out, Ins);
                    Part := '';
                    Before.ReadText(Part);
                    Observer.Observe(Name + 'before-rest', Part);
                end;
            31: // CopyOverContent_AfterWriteText_SourceDrained
                begin
                    Ins.ReadText(Part);
                    Out.WriteText('12');
                    CopyStream(Out, Ins);
                end;
            32: // CopyOverContent_AfterLongerWriteText
                begin
                    Out.WriteText('ABCDEFGHIJKLMNOPQR');
                    CopyStream(Out, Ins);
                end;
            33: // CopyOverContent_AfterNewOutStream
                begin
                    Out.WriteText('12');
                    CreateOut(Kind, Target, Row, TempRow, Mem, Other, Out);
                    CopyStream(Out, Ins);
                end;
            34: // CopyOverContent_InStreamMadeBefore_Read3
                begin
                    CreateIn(Kind, Target, Row, TempRow, Mem, Other, Before);
                    Before.ReadText(Part, 3);
                    CopyStream(Out, Ins);
                    Observer.Observe(Name + 'before-pos', Format(Before.Position()));
                    Observer.Observe(Name + 'before-eos', Format(Before.EOS()));
                    Part := '';
                    Before.ReadText(Part);
                    Observer.Observe(Name + 'before-rest', Part);
                end;
            35: // CopyOverContent_InStreamMadeBefore_Read4
                begin
                    CreateIn(Kind, Target, Row, TempRow, Mem, Other, Before);
                    Before.ReadText(Part, 4);
                    CopyStream(Out, Ins);
                    Observer.Observe(Name + 'before-pos', Format(Before.Position()));
                    Observer.Observe(Name + 'before-eos', Format(Before.EOS()));
                end;
            36: // CopyOverContent_InStreamMadeBefore_Unread_SourceDrained
                begin
                    CreateIn(Kind, Target, Row, TempRow, Mem, Other, Before);
                    Ins.ReadText(Part);
                    CopyStream(Out, Ins);
                    Observer.Observe(Name + 'before-pos', Format(Before.Position()));
                    Observer.Observe(Name + 'before-eos', Format(Before.EOS()));
                    Part := '';
                    Before.ReadText(Part);
                    Observer.Observe(Name + 'before-rest', Part);
                end;
            37: // CopyOverContent_InStreamMadeBefore_Read2_SourceDrained
                begin
                    CreateIn(Kind, Target, Row, TempRow, Mem, Other, Before);
                    Before.ReadText(Part, 2);
                    Ins.ReadText(Part);
                    CopyStream(Out, Ins);
                    Observer.Observe(Name + 'before-pos', Format(Before.Position()));
                    Observer.Observe(Name + 'before-eos', Format(Before.EOS()));
                end;
        end;
        CreateIn(Kind, Target, Row, TempRow, Mem, Other, Ins);
        Part := '';
        Ins.ReadText(Part);
        Observer.Observe(Name + 'text', Part);
        case Kind of
            1:
                begin
                    Observer.Observe(Name + 'length', Format(Target.Length()));
                    exit;
                end;
            2:
                begin
                    Row.Modify();
                    Row.Get(1);
                    Row.CalcFields(Data);
                end;
            3, 7:
                begin
                    TempRow.Modify();
                    TempRow.Get(1);
                    TempRow.CalcFields(Data);
                end;
            4:
                begin
                    Observer.Observe(Name + 'length', Format(Mem.Data.Length()));
                    exit;
                end;
            5, 6:
                begin
                    Other.Modify();
                    Other.Get(2);
                    Other.CalcFields(Data);
                end;
        end;
        CreateIn(Kind, Target, Row, TempRow, Mem, Other, Ins);
        Part := '';
        Ins.ReadText(Part);
        Observer.Observe(Name + 'stored', Part);
    end;

    local procedure CopyOverContentAllKinds(var Observer: Codeunit "Probe Observer"; Shape: Integer)
    var
        Kind: Integer;
    begin
        for Kind := 1 to 6 do
            CopyOverContent(Observer, Kind, Shape);
    end;

    [Test]
    procedure CopyOverContent_Whole()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 1);
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_Whole_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 2);
        Observer.Expect('temp-copied', 'Yes');
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-copied', 'Yes');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-copied', 'Yes');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-copied', 'Yes');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-copied', 'Yes');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-copied', 'Yes');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_Count2Of3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 3);
        Observer.Expect('temp-text', 'XY23456789abcdef');
        Observer.Expect('temp-length', '16');
        Observer.Expect('row-text', 'XY23456789abcdef');
        Observer.Expect('row-stored', 'XY23456789abcdef');
        Observer.Expect('tmp-text', 'XY23456789abcdef');
        Observer.Expect('tmp-stored', 'XY23456789abcdef');
        Observer.Expect('mem-text', 'XY23456789abcdef');
        Observer.Expect('mem-length', '16');
        Observer.Expect('get-text', 'XY');
        Observer.Expect('get-stored', 'XY');
        Observer.Expect('mod-text', 'XY23456789abcdef');
        Observer.Expect('mod-stored', 'XY23456789abcdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_Count2Of3_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 4);
        Observer.Expect('temp-copied', 'Yes');
        Observer.Expect('temp-text', 'XY23456789abcdef');
        Observer.Expect('temp-length', '16');
        Observer.Expect('row-copied', 'Yes');
        Observer.Expect('row-text', 'XY23456789abcdef');
        Observer.Expect('row-stored', 'XY23456789abcdef');
        Observer.Expect('tmp-copied', 'Yes');
        Observer.Expect('tmp-text', 'XY23456789abcdef');
        Observer.Expect('tmp-stored', 'XY23456789abcdef');
        Observer.Expect('mem-copied', 'Yes');
        Observer.Expect('mem-text', 'XY23456789abcdef');
        Observer.Expect('mem-length', '16');
        Observer.Expect('get-copied', 'Yes');
        Observer.Expect('get-text', 'XY');
        Observer.Expect('get-stored', 'XY');
        Observer.Expect('mod-copied', 'Yes');
        Observer.Expect('mod-text', 'XY23456789abcdef');
        Observer.Expect('mod-stored', 'XY23456789abcdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_CountIsAll()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 5);
        Observer.Expect('temp-text', 'XYZ3456789abcdef');
        Observer.Expect('temp-length', '16');
        Observer.Expect('row-text', 'XYZ3456789abcdef');
        Observer.Expect('row-stored', 'XYZ3456789abcdef');
        Observer.Expect('tmp-text', 'XYZ3456789abcdef');
        Observer.Expect('tmp-stored', 'XYZ3456789abcdef');
        Observer.Expect('mem-text', 'XYZ3456789abcdef');
        Observer.Expect('mem-length', '16');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-text', 'XYZ3456789abcdef');
        Observer.Expect('mod-stored', 'XYZ3456789abcdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_Count0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 6);
        Observer.Expect('temp-copied', 'Yes');
        Observer.Expect('temp-text', '0123456789abcdef');
        Observer.Expect('temp-length', '16');
        Observer.Expect('row-copied', 'Yes');
        Observer.Expect('row-text', '0123456789abcdef');
        Observer.Expect('row-stored', '0123456789abcdef');
        Observer.Expect('tmp-copied', 'Yes');
        Observer.Expect('tmp-text', '0123456789abcdef');
        Observer.Expect('tmp-stored', '0123456789abcdef');
        Observer.Expect('mem-copied', 'Yes');
        Observer.Expect('mem-text', '0123456789abcdef');
        Observer.Expect('mem-length', '16');
        Observer.Expect('get-copied', 'Yes');
        Observer.Expect('get-text', '');
        Observer.Expect('get-stored', '0123456789abcdef');
        Observer.Expect('mod-copied', 'Yes');
        Observer.Expect('mod-text', '0123456789abcdef');
        Observer.Expect('mod-stored', '0123456789abcdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_CountBeyond_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 7);
        Observer.Expect('temp-copied', 'No');
        Observer.Expect('temp-text', 'XYZ3456789abcdef');
        Observer.Expect('temp-length', '16');
        Observer.Expect('row-copied', 'No');
        Observer.Expect('row-text', 'XYZ3456789abcdef');
        Observer.Expect('row-stored', 'XYZ3456789abcdef');
        Observer.Expect('tmp-copied', 'No');
        Observer.Expect('tmp-text', 'XYZ3456789abcdef');
        Observer.Expect('tmp-stored', 'XYZ3456789abcdef');
        Observer.Expect('mem-copied', 'No');
        Observer.Expect('mem-text', 'XYZ3456789abcdef');
        Observer.Expect('mem-length', '16');
        Observer.Expect('get-copied', 'No');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-copied', 'No');
        Observer.Expect('mod-text', 'XYZ3456789abcdef');
        Observer.Expect('mod-stored', 'XYZ3456789abcdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_CountNegative_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 8);
        Observer.Expect('temp-copied', 'No');
        Observer.Expect('temp-text', '0123456789abcdef');
        Observer.Expect('temp-length', '16');
        Observer.Expect('row-copied', 'No');
        Observer.Expect('row-text', '0123456789abcdef');
        Observer.Expect('row-stored', '0123456789abcdef');
        Observer.Expect('tmp-copied', 'No');
        Observer.Expect('tmp-text', '0123456789abcdef');
        Observer.Expect('tmp-stored', '0123456789abcdef');
        Observer.Expect('mem-copied', 'No');
        Observer.Expect('mem-text', '0123456789abcdef');
        Observer.Expect('mem-length', '16');
        Observer.Expect('get-copied', 'No');
        Observer.Expect('get-text', '');
        Observer.Expect('get-stored', '0123456789abcdef');
        Observer.Expect('mod-copied', 'No');
        Observer.Expect('mod-text', '0123456789abcdef');
        Observer.Expect('mod-stored', '0123456789abcdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_SourceRead1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 9);
        Observer.Expect('temp-text', 'YZ');
        Observer.Expect('temp-length', '2');
        Observer.Expect('row-text', 'YZ');
        Observer.Expect('row-stored', 'YZ');
        Observer.Expect('tmp-text', 'YZ');
        Observer.Expect('tmp-stored', 'YZ');
        Observer.Expect('mem-text', 'YZ');
        Observer.Expect('mem-length', '2');
        Observer.Expect('get-text', 'YZ');
        Observer.Expect('get-stored', 'YZ');
        Observer.Expect('mod-text', 'YZ');
        Observer.Expect('mod-stored', 'YZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_SourceDrained()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 10);
        Observer.Expect('temp-text', '');
        Observer.Expect('temp-length', '0');
        Observer.Expect('row-text', '');
        Observer.Expect('row-stored', '');
        Observer.Expect('tmp-text', '');
        Observer.Expect('tmp-stored', '');
        Observer.Expect('mem-text', '');
        Observer.Expect('mem-length', '0');
        Observer.Expect('get-text', '');
        Observer.Expect('get-stored', '');
        Observer.Expect('mod-text', '');
        Observer.Expect('mod-stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_SourceEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 11);
        Observer.Expect('temp-text', '');
        Observer.Expect('temp-length', '0');
        Observer.Expect('row-text', '');
        Observer.Expect('row-stored', '');
        Observer.Expect('tmp-text', '');
        Observer.Expect('tmp-stored', '');
        Observer.Expect('mem-text', '');
        Observer.Expect('mem-length', '0');
        Observer.Expect('get-text', '');
        Observer.Expect('get-stored', '');
        Observer.Expect('mod-text', '');
        Observer.Expect('mod-stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_SourceEmptied()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 12);
        Observer.Expect('temp-text', '');
        Observer.Expect('temp-length', '0');
        Observer.Expect('row-text', '');
        Observer.Expect('row-stored', '');
        Observer.Expect('tmp-text', '');
        Observer.Expect('tmp-stored', '');
        Observer.Expect('mem-text', '');
        Observer.Expect('mem-length', '0');
        Observer.Expect('get-text', '');
        Observer.Expect('get-stored', '');
        Observer.Expect('mod-text', '');
        Observer.Expect('mod-stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_AfterWriteText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 13);
        Observer.Expect('temp-text', '12XYZ');
        Observer.Expect('temp-length', '5');
        Observer.Expect('row-text', '12XYZ');
        Observer.Expect('row-stored', '12XYZ');
        Observer.Expect('tmp-text', '12XYZ');
        Observer.Expect('tmp-stored', '12XYZ');
        Observer.Expect('mem-text', '12XYZ');
        Observer.Expect('mem-length', '5');
        Observer.Expect('get-text', '12XYZ');
        Observer.Expect('get-stored', '12XYZ');
        Observer.Expect('mod-text', '12XYZ');
        Observer.Expect('mod-stored', '12XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_AfterEmptyWriteText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 14);
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_ThenWriteText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 15);
        Observer.Expect('temp-text', 'XYZ12');
        Observer.Expect('temp-length', '5');
        Observer.Expect('row-text', 'XYZ12');
        Observer.Expect('row-stored', 'XYZ12');
        Observer.Expect('tmp-text', 'XYZ12');
        Observer.Expect('tmp-stored', 'XYZ12');
        Observer.Expect('mem-text', 'XYZ12');
        Observer.Expect('mem-length', '5');
        Observer.Expect('get-text', 'XYZ12');
        Observer.Expect('get-stored', 'XYZ12');
        Observer.Expect('mod-text', 'XYZ12');
        Observer.Expect('mod-stored', 'XYZ12');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_ThenEmptyWriteText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 16);
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_Twice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 17);
        Observer.Expect('temp-text', 'XYZXYZ');
        Observer.Expect('temp-length', '6');
        Observer.Expect('row-text', 'XYZXYZ');
        Observer.Expect('row-stored', 'XYZXYZ');
        Observer.Expect('tmp-text', 'XYZXYZ');
        Observer.Expect('tmp-stored', 'XYZXYZ');
        Observer.Expect('mem-text', 'XYZXYZ');
        Observer.Expect('mem-length', '6');
        Observer.Expect('get-text', 'XYZXYZ');
        Observer.Expect('get-stored', 'XYZXYZ');
        Observer.Expect('mod-text', 'XYZXYZ');
        Observer.Expect('mod-stored', 'XYZXYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TwiceDrained()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 18);
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_CountThenWhole()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 19);
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_WholeThenCount()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 20);
        Observer.Expect('temp-text', 'XYZXY');
        Observer.Expect('temp-length', '5');
        Observer.Expect('row-text', 'XYZXY');
        Observer.Expect('row-stored', 'XYZXY');
        Observer.Expect('tmp-text', 'XYZXY');
        Observer.Expect('tmp-stored', 'XYZXY');
        Observer.Expect('mem-text', 'XYZXY');
        Observer.Expect('mem-length', '5');
        Observer.Expect('get-text', 'XYZXY');
        Observer.Expect('get-stored', 'XYZXY');
        Observer.Expect('mod-text', 'XYZXY');
        Observer.Expect('mod-stored', 'XYZXY');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_WriteText_Twice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 21);
        Observer.Expect('temp-text', '12XYZXYZ');
        Observer.Expect('temp-length', '8');
        Observer.Expect('row-text', '12XYZXYZ');
        Observer.Expect('row-stored', '12XYZXYZ');
        Observer.Expect('tmp-text', '12XYZXYZ');
        Observer.Expect('tmp-stored', '12XYZXYZ');
        Observer.Expect('mem-text', '12XYZXYZ');
        Observer.Expect('mem-length', '8');
        Observer.Expect('get-text', '12XYZXYZ');
        Observer.Expect('get-stored', '12XYZXYZ');
        Observer.Expect('mod-text', '12XYZXYZ');
        Observer.Expect('mod-stored', '12XYZXYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_EqualLength()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 22);
        Observer.Expect('temp-text', 'ABCDEFGHIJKLMNOP');
        Observer.Expect('temp-length', '16');
        Observer.Expect('row-text', 'ABCDEFGHIJKLMNOP');
        Observer.Expect('row-stored', 'ABCDEFGHIJKLMNOP');
        Observer.Expect('tmp-text', 'ABCDEFGHIJKLMNOP');
        Observer.Expect('tmp-stored', 'ABCDEFGHIJKLMNOP');
        Observer.Expect('mem-text', 'ABCDEFGHIJKLMNOP');
        Observer.Expect('mem-length', '16');
        Observer.Expect('get-text', 'ABCDEFGHIJKLMNOP');
        Observer.Expect('get-stored', 'ABCDEFGHIJKLMNOP');
        Observer.Expect('mod-text', 'ABCDEFGHIJKLMNOP');
        Observer.Expect('mod-stored', 'ABCDEFGHIJKLMNOP');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_OneShorter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 23);
        Observer.Expect('temp-text', 'ABCDEFGHIJKLMNO');
        Observer.Expect('temp-length', '15');
        Observer.Expect('row-text', 'ABCDEFGHIJKLMNO');
        Observer.Expect('row-stored', 'ABCDEFGHIJKLMNO');
        Observer.Expect('tmp-text', 'ABCDEFGHIJKLMNO');
        Observer.Expect('tmp-stored', 'ABCDEFGHIJKLMNO');
        Observer.Expect('mem-text', 'ABCDEFGHIJKLMNO');
        Observer.Expect('mem-length', '15');
        Observer.Expect('get-text', 'ABCDEFGHIJKLMNO');
        Observer.Expect('get-stored', 'ABCDEFGHIJKLMNO');
        Observer.Expect('mod-text', 'ABCDEFGHIJKLMNO');
        Observer.Expect('mod-stored', 'ABCDEFGHIJKLMNO');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_Longer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 24);
        Observer.Expect('temp-text', 'ABCDEFGHIJKLMNOPQR');
        Observer.Expect('temp-length', '18');
        Observer.Expect('row-text', 'ABCDEFGHIJKLMNOPQR');
        Observer.Expect('row-stored', 'ABCDEFGHIJKLMNOPQR');
        Observer.Expect('tmp-text', 'ABCDEFGHIJKLMNOPQR');
        Observer.Expect('tmp-stored', 'ABCDEFGHIJKLMNOPQR');
        Observer.Expect('mem-text', 'ABCDEFGHIJKLMNOPQR');
        Observer.Expect('mem-length', '18');
        Observer.Expect('get-text', 'ABCDEFGHIJKLMNOPQR');
        Observer.Expect('get-stored', 'ABCDEFGHIJKLMNOPQR');
        Observer.Expect('mod-text', 'ABCDEFGHIJKLMNOPQR');
        Observer.Expect('mod-stored', 'ABCDEFGHIJKLMNOPQR');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_PassedByVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 25);
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_OtherOutStreamWrote()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 26);
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_OtherOutStreamWritesAfter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 27);
        Observer.Expect('temp-text', '12345');
        Observer.Expect('temp-length', '5');
        Observer.Expect('row-text', '12345');
        Observer.Expect('row-stored', '12345');
        Observer.Expect('tmp-text', '12345');
        Observer.Expect('tmp-stored', '12345');
        Observer.Expect('mem-text', '12345');
        Observer.Expect('mem-length', '5');
        Observer.Expect('get-text', '12345');
        Observer.Expect('get-stored', '12345');
        Observer.Expect('mod-text', '12345');
        Observer.Expect('mod-stored', '12345');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_InStreamMadeBefore_Read5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 28);
        Observer.Expect('temp-before-pos', '6');
        Observer.Expect('temp-before-eos', 'Yes');
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-before-pos', '6');
        Observer.Expect('row-before-eos', 'Yes');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-before-pos', '6');
        Observer.Expect('tmp-before-eos', 'Yes');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-before-pos', '6');
        Observer.Expect('mem-before-eos', 'Yes');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-before-pos', '1');
        Observer.Expect('get-before-eos', 'No');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-before-pos', '6');
        Observer.Expect('mod-before-eos', 'Yes');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_InStreamMadeBefore_Read2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 29);
        Observer.Expect('temp-before-rest', 'Z');
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-before-rest', 'Z');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-before-rest', 'Z');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-before-rest', 'Z');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-before-rest', 'XYZ');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-before-rest', 'Z');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_InStreamMadeBefore_Unread()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 30);
        Observer.Expect('temp-before-rest', 'XYZ');
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-before-rest', 'XYZ');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-before-rest', 'XYZ');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-before-rest', 'XYZ');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-before-rest', 'XYZ');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-before-rest', 'XYZ');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_AfterWriteText_SourceDrained()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 31);
        Observer.Expect('temp-text', '12');
        Observer.Expect('temp-length', '2');
        Observer.Expect('row-text', '12');
        Observer.Expect('row-stored', '12');
        Observer.Expect('tmp-text', '12');
        Observer.Expect('tmp-stored', '12');
        Observer.Expect('mem-text', '12');
        Observer.Expect('mem-length', '2');
        Observer.Expect('get-text', '12');
        Observer.Expect('get-stored', '12');
        Observer.Expect('mod-text', '12');
        Observer.Expect('mod-stored', '12');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_AfterLongerWriteText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 32);
        Observer.Expect('temp-text', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Expect('temp-length', '21');
        Observer.Expect('row-text', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Expect('row-stored', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Expect('tmp-text', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Expect('tmp-stored', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Expect('mem-text', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Expect('mem-length', '21');
        Observer.Expect('get-text', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Expect('get-stored', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Expect('mod-text', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Expect('mod-stored', 'ABCDEFGHIJKLMNOPQRXYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_AfterNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 33);
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRowGet_Whole()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContent(Observer, 7, 1);
        Observer.Expect('tget-text', 'XYZ');
        Observer.Expect('tget-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRowGet_Count2Of3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContent(Observer, 7, 3);
        Observer.Expect('tget-text', 'XY');
        Observer.Expect('tget-stored', 'XY');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRowGet_Count0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContent(Observer, 7, 6);
        Observer.Expect('tget-copied', 'Yes');
        Observer.Expect('tget-text', '');
        Observer.Expect('tget-stored', '0123456789abcdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRowGet_SourceDrained()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContent(Observer, 7, 10);
        Observer.Expect('tget-text', '');
        Observer.Expect('tget-stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRowGet_AfterWriteText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContent(Observer, 7, 13);
        Observer.Expect('tget-text', '12XYZ');
        Observer.Expect('tget-stored', '12XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRowGet_ThenWriteText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContent(Observer, 7, 15);
        Observer.Expect('tget-text', 'XYZ12');
        Observer.Expect('tget-stored', 'XYZ12');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRowGet_Twice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContent(Observer, 7, 17);
        Observer.Expect('tget-text', 'XYZXYZ');
        Observer.Expect('tget-stored', 'XYZXYZ');
        Observer.Verify();
    end;

    // The source of the copy: 1 stored row after CalcFields, 2 temporary row, 3 record variable never inserted, 4 HttpContent,
    // 5 a resource of the app, 6 a Temp Blob.
    local procedure CopyOverContentFrom(var Observer: Codeunit "Probe Observer"; Name: Text; From: Integer; Count: Integer)
    var
        Row: Record "LT StT Rec";
        TempRow: Record "LT StT Rec" temporary;
        Mem: Record "LT StT Rec";
        Target: Codeunit "Temp Blob";
        Source: Codeunit "Temp Blob";
        Content: HttpContent;
        Out: OutStream;
        SourceOut: OutStream;
        Ins: InStream;
        i: Integer;
        T: Text;
    begin
        Target.CreateOutStream(Out);
        for i := 1 to 20 do
            Out.WriteText('0123456789');
        case From of
            1:
                begin
                    Fresh(Row);
                    Row.Data.CreateOutStream(SourceOut);
                    SourceOut.WriteText('XYZ');
                    Row.Modify();
                    Row.Get(1);
                    Row.CalcFields(Data);
                    Row.Data.CreateInStream(Ins);
                end;
            2:
                begin
                    TempRow.Data.CreateOutStream(SourceOut);
                    SourceOut.WriteText('XYZ');
                    TempRow.Insert();
                    TempRow.CalcFields(Data);
                    TempRow.Data.CreateInStream(Ins);
                end;
            3:
                begin
                    Mem.Data.CreateOutStream(SourceOut);
                    SourceOut.WriteText('XYZ');
                    Mem.Data.CreateInStream(Ins);
                end;
            4:
                begin
                    Content.WriteFrom('XYZ');
                    Content.ReadAs(Ins);
                end;
            5:
                NavApp.GetResource('greeting.txt', Ins);
            6:
                begin
                    Source.CreateOutStream(SourceOut);
                    SourceOut.WriteText('XYZ');
                    Source.CreateInStream(Ins);
                end;
        end;
        Target.CreateOutStream(Out);
        if Count = 0 then
            CopyStream(Out, Ins)
        else
            CopyStream(Out, Ins, Count);
        Observer.Observe(Name + '-length', Format(Target.Length()));
        Target.CreateInStream(Ins);
        Ins.ReadText(T, 12);
        Observer.Observe(Name + '-start', T);
    end;

    [Test]
    procedure CopyOverContent_Source_Kinds()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentFrom(Observer, 'row', 1, 0);
        CopyOverContentFrom(Observer, 'tmp', 2, 0);
        CopyOverContentFrom(Observer, 'mem', 3, 0);
        CopyOverContentFrom(Observer, 'http', 4, 0);
        CopyOverContentFrom(Observer, 'resource', 5, 0);
        CopyOverContentFrom(Observer, 'temp', 6, 0);
        Observer.Expect('row-length', '3');
        Observer.Expect('row-start', 'XYZ');
        Observer.Expect('tmp-length', '3');
        Observer.Expect('tmp-start', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('mem-start', 'XYZ');
        Observer.Expect('http-length', '3');
        Observer.Expect('http-start', 'XYZ');
        Observer.Expect('resource-length', '28');
        Observer.Expect('resource-start', 'Hello from p');
        Observer.Expect('temp-length', '3');
        Observer.Expect('temp-start', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_Source_KindsWithCount()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentFrom(Observer, 'row', 1, 2);
        CopyOverContentFrom(Observer, 'tmp', 2, 2);
        CopyOverContentFrom(Observer, 'mem', 3, 2);
        CopyOverContentFrom(Observer, 'http', 4, 2);
        CopyOverContentFrom(Observer, 'resource', 5, 2);
        CopyOverContentFrom(Observer, 'temp', 6, 2);
        Observer.Expect('row-length', '200');
        Observer.Expect('row-start', 'XY2345678901');
        Observer.Expect('tmp-length', '200');
        Observer.Expect('tmp-start', 'XY2345678901');
        Observer.Expect('mem-length', '200');
        Observer.Expect('mem-start', 'XY2345678901');
        Observer.Expect('http-length', '200');
        Observer.Expect('http-start', 'XY2345678901');
        Observer.Expect('resource-length', '200');
        Observer.Expect('resource-start', 'He2345678901');
        Observer.Expect('temp-length', '200');
        Observer.Expect('temp-start', 'XY2345678901');
        Observer.Verify();
    end;

    // Sizes beyond one copy buffer: Old and New are counts of 1000 characters.
    local procedure CopyOverContentSize(var Observer: Codeunit "Probe Observer"; Name: Text; Old: Integer; New: Integer; Skip: Integer)
    var
        Target: Codeunit "Temp Blob";
        Source: Codeunit "Temp Blob";
        Out: OutStream;
        Ins: InStream;
        T: Text;
        Rest: Text;
    begin
        Target.CreateOutStream(Out);
        Out.WriteText(PadStr('', Old * 1000, 'o'));
        Source.CreateOutStream(Out);
        Out.WriteText(PadStr('', New * 1000, 'n'));
        Source.CreateInStream(Ins);
        Target.CreateOutStream(Out);
        if Skip > 0 then
            Out.WriteText(PadStr('', Skip, 's'));
        CopyStream(Out, Ins);
        Target.CreateInStream(Ins);
        Ins.ReadText(T);
        Rest := DelChr(T, '=', 'n');
        Observer.Observe(Name + '-length', Format(Target.Length(), 0, 9));
        Observer.Observe(Name + '-new', Format(StrLen(T) - StrLen(Rest), 0, 9));
        Observer.Observe(Name + '-skip', Format(StrLen(Rest) - StrLen(DelChr(Rest, '=', 's')), 0, 9));
    end;

    [Test]
    procedure CopyOverContent_Sizes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentSize(Observer, '300-over-by-100', 300, 100, 0);
        CopyOverContentSize(Observer, '100-over-by-300', 100, 300, 0);
        CopyOverContentSize(Observer, '300-over-by-81', 300, 81, 0);
        CopyOverContentSize(Observer, '300-over-by-100-after-10', 300, 100, 10);
        Observer.Expect('300-over-by-100-length', '100000');
        Observer.Expect('300-over-by-100-new', '100000');
        Observer.Expect('300-over-by-100-skip', '0');
        Observer.Expect('100-over-by-300-length', '300000');
        Observer.Expect('100-over-by-300-new', '300000');
        Observer.Expect('100-over-by-300-skip', '0');
        Observer.Expect('300-over-by-81-length', '81000');
        Observer.Expect('300-over-by-81-new', '81000');
        Observer.Expect('300-over-by-81-skip', '0');
        Observer.Expect('300-over-by-100-after-10-length', '100010');
        Observer.Expect('300-over-by-100-after-10-new', '100000');
        Observer.Expect('300-over-by-100-after-10-skip', '10');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_CountBeyond_Statement()
    var
        Target: Codeunit "Temp Blob";
        Source: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Target.CreateOutStream(Out);
        Out.WriteText('0123456789abcdef');
        Source.CreateOutStream(Out);
        Out.WriteText('XYZ');
        Source.CreateInStream(Ins);
        Target.CreateOutStream(Out);
        asserterror CopyStream(Out, Ins, 100);
        Observer.ObserveError('error');
        Observer.Observe('length', Format(Target.Length()));
        Target.CreateInStream(Ins);
        Ins.ReadText(T);
        Observer.Observe('text', T);
        Observer.Expect('error|text', 'An invalid length 100 was specified in stream function. 3 was expected.');
        Observer.Expect('error|code', 'InvalidStreamLength');
        Observer.Expect('length', '16');
        Observer.Expect('text', 'XYZ3456789abcdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempBlobAssigned_BothCut()
    var
        Target: Codeunit "Temp Blob";
        Assigned: Codeunit "Temp Blob";
        Source: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Target.CreateOutStream(Out);
        Out.WriteText('0123456789abcdef');
        Assigned := Target;
        Source.CreateOutStream(Out);
        Out.WriteText('XYZ');
        Source.CreateInStream(Ins);
        Target.CreateOutStream(Out);
        CopyStream(Out, Ins);
        Observer.Observe('length', Format(Target.Length()));
        Observer.Observe('assigned-length', Format(Assigned.Length()));
        Assigned.CreateInStream(Ins);
        Ins.ReadText(T);
        Observer.Observe('assigned-text', T);
        Observer.Expect('length', '3');
        Observer.Expect('assigned-length', '3');
        Observer.Expect('assigned-text', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_SourceDrained_HasValue()
    var
        Target: Codeunit "Temp Blob";
        Source: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
    begin
        Target.CreateOutStream(Out);
        Out.WriteText('0123456789abcdef');
        Source.CreateInStream(Ins);
        Target.CreateOutStream(Out);
        CopyStream(Out, Ins);
        Observer.Observe('has', Format(Target.HasValue()));
        Observer.Observe('length', Format(Target.Length()));
        Observer.Expect('has', 'No');
        Observer.Expect('length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_Utf16OutStream()
    var
        Target: Codeunit "Temp Blob";
        Source: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Target.CreateOutStream(Out, TextEncoding::UTF16);
        Out.WriteText('0123456789abcdef');
        Observer.Observe('length-before', Format(Target.Length()));
        Source.CreateOutStream(Out, TextEncoding::UTF16);
        Out.WriteText('XYZ');
        Source.CreateInStream(Ins, TextEncoding::UTF16);
        Target.CreateOutStream(Out, TextEncoding::UTF16);
        Out.WriteText('12');
        CopyStream(Out, Ins);
        Observer.Observe('length', Format(Target.Length()));
        Target.CreateInStream(Ins, TextEncoding::UTF16);
        Ins.ReadText(T);
        Observer.Observe('text', T);
        Observer.Expect('length-before', '32');
        Observer.Expect('length', '10');
        Observer.Expect('text', '12XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_NoModify_GetAgain()
    var
        Row: Record "LT StT Rec";
        TempRow: Record "LT StT Rec" temporary;
        Source: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Source.CreateOutStream(Out);
        Out.WriteText('XYZ');
        Fresh(Row);
        Row.Data.CreateOutStream(Out);
        Out.WriteText('0123456789abcdef');
        Row.Modify();
        Row.Data.CreateOutStream(Out);
        Source.CreateInStream(Ins);
        CopyStream(Out, Ins);
        Row.Get(1);
        Row.CalcFields(Data);
        Row.Data.CreateInStream(Ins);
        Ins.ReadText(T);
        Observer.Observe('row', T);
        TempRow.Id := 1;
        TempRow.Insert();
        TempRow.Data.CreateOutStream(Out);
        Out.WriteText('0123456789abcdef');
        TempRow.Modify();
        TempRow.Data.CreateOutStream(Out);
        Source.CreateInStream(Ins);
        CopyStream(Out, Ins);
        TempRow.Get(1);
        TempRow.CalcFields(Data);
        TempRow.Data.CreateInStream(Ins);
        T := '';
        Ins.ReadText(T);
        Observer.Observe('tmp', T);
        Observer.Expect('row', '0123456789abcdef');
        Observer.Expect('tmp', '0123456789abcdef');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_InStreamMadeBefore_Read3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 34);
        Observer.Expect('temp-before-pos', '4');
        Observer.Expect('temp-before-eos', 'Yes');
        Observer.Expect('temp-before-rest', '');
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-before-pos', '4');
        Observer.Expect('row-before-eos', 'Yes');
        Observer.Expect('row-before-rest', '');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-before-pos', '4');
        Observer.Expect('tmp-before-eos', 'Yes');
        Observer.Expect('tmp-before-rest', '');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-before-pos', '4');
        Observer.Expect('mem-before-eos', 'Yes');
        Observer.Expect('mem-before-rest', '');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-before-pos', '1');
        Observer.Expect('get-before-eos', 'No');
        Observer.Expect('get-before-rest', 'XYZ');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-before-pos', '4');
        Observer.Expect('mod-before-eos', 'Yes');
        Observer.Expect('mod-before-rest', '');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_InStreamMadeBefore_Read4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 35);
        Observer.Expect('temp-before-pos', '5');
        Observer.Expect('temp-before-eos', 'Yes');
        Observer.Expect('temp-text', 'XYZ');
        Observer.Expect('temp-length', '3');
        Observer.Expect('row-before-pos', '5');
        Observer.Expect('row-before-eos', 'Yes');
        Observer.Expect('row-text', 'XYZ');
        Observer.Expect('row-stored', 'XYZ');
        Observer.Expect('tmp-before-pos', '5');
        Observer.Expect('tmp-before-eos', 'Yes');
        Observer.Expect('tmp-text', 'XYZ');
        Observer.Expect('tmp-stored', 'XYZ');
        Observer.Expect('mem-before-pos', '5');
        Observer.Expect('mem-before-eos', 'Yes');
        Observer.Expect('mem-text', 'XYZ');
        Observer.Expect('mem-length', '3');
        Observer.Expect('get-before-pos', '1');
        Observer.Expect('get-before-eos', 'No');
        Observer.Expect('get-text', 'XYZ');
        Observer.Expect('get-stored', 'XYZ');
        Observer.Expect('mod-before-pos', '5');
        Observer.Expect('mod-before-eos', 'Yes');
        Observer.Expect('mod-text', 'XYZ');
        Observer.Expect('mod-stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_InStreamMadeBefore_Unread_SourceDrained()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 36);
        Observer.Expect('temp-before-pos', '1');
        Observer.Expect('temp-before-eos', 'Yes');
        Observer.Expect('temp-before-rest', '');
        Observer.Expect('temp-text', '');
        Observer.Expect('temp-length', '0');
        Observer.Expect('row-before-pos', '1');
        Observer.Expect('row-before-eos', 'Yes');
        Observer.Expect('row-before-rest', '');
        Observer.Expect('row-text', '');
        Observer.Expect('row-stored', '');
        Observer.Expect('tmp-before-pos', '1');
        Observer.Expect('tmp-before-eos', 'Yes');
        Observer.Expect('tmp-before-rest', '');
        Observer.Expect('tmp-text', '');
        Observer.Expect('tmp-stored', '');
        Observer.Expect('mem-before-pos', '1');
        Observer.Expect('mem-before-eos', 'Yes');
        Observer.Expect('mem-before-rest', '');
        Observer.Expect('mem-text', '');
        Observer.Expect('mem-length', '0');
        Observer.Expect('get-before-pos', '1');
        Observer.Expect('get-before-eos', 'Yes');
        Observer.Expect('get-before-rest', '');
        Observer.Expect('get-text', '');
        Observer.Expect('get-stored', '');
        Observer.Expect('mod-before-pos', '1');
        Observer.Expect('mod-before-eos', 'Yes');
        Observer.Expect('mod-before-rest', '');
        Observer.Expect('mod-text', '');
        Observer.Expect('mod-stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_InStreamMadeBefore_Read2_SourceDrained()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverContentAllKinds(Observer, 37);
        Observer.Expect('temp-before-pos', '3');
        Observer.Expect('temp-before-eos', 'Yes');
        Observer.Expect('temp-text', '');
        Observer.Expect('temp-length', '0');
        Observer.Expect('row-before-pos', '3');
        Observer.Expect('row-before-eos', 'Yes');
        Observer.Expect('row-text', '');
        Observer.Expect('row-stored', '');
        Observer.Expect('tmp-before-pos', '3');
        Observer.Expect('tmp-before-eos', 'Yes');
        Observer.Expect('tmp-text', '');
        Observer.Expect('tmp-stored', '');
        Observer.Expect('mem-before-pos', '3');
        Observer.Expect('mem-before-eos', 'Yes');
        Observer.Expect('mem-text', '');
        Observer.Expect('mem-length', '0');
        Observer.Expect('get-before-pos', '1');
        Observer.Expect('get-before-eos', 'Yes');
        Observer.Expect('get-text', '');
        Observer.Expect('get-stored', '');
        Observer.Expect('mod-before-pos', '3');
        Observer.Expect('mod-before-eos', 'Yes');
        Observer.Expect('mod-text', '');
        Observer.Expect('mod-stored', '');
        Observer.Verify();
    end;

    // A temporary row read without CalcFields by Route, then a copy of 'XYZ' over its 16 characters.
    local procedure CopyOverUnloadedTempRow(var Observer: Codeunit "Probe Observer"; Route: Integer)
    var
        Writer: Record "LT StT Rec" temporary;
        TempRow: Record "LT StT Rec" temporary;
        Copied: Record "LT StT Rec" temporary;
        CopiedRows: array[2] of Record "LT StT Rec" temporary;
        Holder: Variant;
        Ref: RecordRef;
        RowId: Guid;
        i: Integer;
        Out: OutStream;
    begin
        Writer.Copy(TempRow, true);
        for i := 1 to 3 do begin
            Writer.Init();
            Writer.Id := i;
            Clear(Writer.Data);
            Writer.Data.CreateOutStream(Out);
            Out.WriteText('0123456789abcdef');
            Writer.Insert();
        end;
        Writer.Get(2);
        RowId := Writer.SystemId;
        case Route of
            1:
                TempRow.GetBySystemId(RowId); // the null id of a temporary row that kept none: reads the first row
            2:
                TempRow.FindFirst();
            3:
                TempRow.FindLast();
            4:
                TempRow.Find('-');
            5:
                TempRow.Find('+');
            6:
                begin
                    TempRow.Id := 2;
                    TempRow.Find('=');
                end;
            7:
                begin
                    TempRow.Id := 2;
                    TempRow.Find('>');
                end;
            8:
                begin
                    TempRow.Id := 2;
                    TempRow.Find('<');
                end;
            9:
                TempRow.FindSet();
            10:
                begin
                    TempRow.FindSet();
                    TempRow.Next();
                end;
            11:
                begin
                    TempRow.Get(1);
                    TempRow.Next(2);
                end;
            12:
                begin
                    TempRow.Get(3);
                    TempRow.Rename(9);
                end;
            13:
                begin
                    TempRow.FindFirst();
                    TempRow.Rename(9);
                end;
            14:
                begin
                    TempRow.Get(2);
                    Copied.Copy(TempRow);
                    CopyOverUnloaded(Observer, Copied, false);
                    exit;
                end;
            15:
                begin
                    TempRow.Get(2);
                    CopyOverUnloadedByValue(Observer, TempRow);
                    exit;
                end;
            16:
                begin
                    TempRow.Get(2);
                    Copied := TempRow;
                    CopyOverUnloaded(Observer, Copied, false);
                    exit;
                end;
            17:
                begin
                    TempRow.Get(2);
                    CopiedRows[2] := TempRow;
                    CopyOverUnloaded(Observer, CopiedRows[2], false);
                    exit;
                end;
            18:
                begin
                    TempRow.Get(2);
                    Holder := TempRow;
                    Copied := Holder;
                    CopyOverUnloaded(Observer, Copied, false);
                    exit;
                end;
            19:
                begin
                    TempRow.Get(2);
                    Ref.GetTable(TempRow);
                    Ref.SetTable(Copied);
                    CopyOverUnloaded(Observer, Copied, false);
                    exit;
                end;
            20:
                begin
                    TempRow.Get(2);
                    Copied := ReturnRow(TempRow);
                    CopyOverUnloaded(Observer, Copied, false);
                    exit;
                end;
        end;
        CopyOverUnloaded(Observer, TempRow, true);
    end;

    local procedure ReturnRow(var TempRow: Record "LT StT Rec" temporary) Returned: Record "LT StT Rec" temporary
    begin
        Returned := TempRow;
    end;

    local procedure CopyOverUnloadedByValue(var Observer: Codeunit "Probe Observer"; TempRow: Record "LT StT Rec" temporary)
    begin
        CopyOverUnloaded(Observer, TempRow, false);
    end;

    local procedure CopyOverUnloaded(var Observer: Codeunit "Probe Observer"; var TempRow: Record "LT StT Rec" temporary; Stored: Boolean)
    var
        Source: Codeunit "Temp Blob";
        Out: OutStream;
        Ins: InStream;
        Part: Text;
    begin
        Source.CreateOutStream(Out);
        Out.WriteText('XYZ');
        Source.CreateInStream(Ins);
        Observer.Observe('id', Format(TempRow.Id));
        TempRow.Data.CreateOutStream(Out);
        CopyStream(Out, Ins);
        TempRow.Data.CreateInStream(Ins);
        Ins.ReadText(Part);
        Observer.Observe('text', Part);
        Observer.Observe('length', Format(TempRow.Data.Length()));
        if not Stored then
            exit;
        TempRow.Modify();
        TempRow.Get(TempRow.Id);
        TempRow.CalcFields(Data);
        TempRow.Data.CreateInStream(Ins);
        Part := '';
        Ins.ReadText(Part);
        Observer.Observe('stored', Part);
    end;

    [Test]
    procedure CopyOverContent_TempRow_GetBySystemId()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 1);
        Observer.Expect('id', '1');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 2);
        Observer.Expect('id', '1');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindLast()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 3);
        Observer.Expect('id', '3');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 4);
        Observer.Expect('id', '1');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindPlus()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 5);
        Observer.Expect('id', '3');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindEquals()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 6);
        Observer.Expect('id', '2');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindGreater()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 7);
        Observer.Expect('id', '3');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindLess()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 8);
        Observer.Expect('id', '1');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 9);
        Observer.Expect('id', '1');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 10);
        Observer.Expect('id', '2');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_NextWithoutFindSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 11);
        Observer.Expect('id', '3');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_Get_Rename()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 12);
        Observer.Expect('id', '9');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_FindFirst_Rename()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 13);
        Observer.Expect('id', '9');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Expect('stored', 'XYZ');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_Get_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 14);
        Observer.Expect('id', '2');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_Get_ByValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 15);
        Observer.Expect('id', '2');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_Get_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 16);
        Observer.Expect('id', '2');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_Get_AssignArrayElement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 17);
        Observer.Expect('id', '2');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_Get_Variant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 18);
        Observer.Expect('id', '2');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_Get_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 19);
        Observer.Expect('id', '2');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Verify();
    end;

    [Test]
    procedure CopyOverContent_TempRow_Get_Returned()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CopyOverUnloadedTempRow(Observer, 20);
        Observer.Expect('id', '2');
        Observer.Expect('text', 'XYZ');
        Observer.Expect('length', '3');
        Observer.Verify();
    end;
}
