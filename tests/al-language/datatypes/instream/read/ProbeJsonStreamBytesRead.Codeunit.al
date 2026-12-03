// Probe: bytes JsonObject.WriteTo(OutStream) produces per stream encoding, JsonObject.ReadFrom(InStream) on streams with
// a byte order mark and a partial read, and InStream.Read(Text) on WriteText / Write(Text) content.
codeunit 56809 "Probe Json Stream Bytes Read"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure BytesOf(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        Base64: Codeunit "Base64 Convert";
    begin
        TempBlob.CreateInStream(InS);
        exit(Format(TempBlob.Length()) + ' bytes, base64=' + Base64.ToBase64(InS));
    end;

    [Test]
    procedure InStreamRead_Text_AfterWriteTextAndAfterWriteText_NonAscii()
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Txt: Text;
        Txt2: Text;
        Ret: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.Write('hello');
        OutS.Write('wörld');
        Observer.Observe('bytesWritten', BytesOf(TempBlob));
        TempBlob.CreateInStream(InS);
        Ret := InS.Read(Txt);
        Observer.Observe('firstReturn', Format(Ret));
        Observer.Observe('firstText', Txt);
        Ret := InS.Read(Txt2);
        Observer.Observe('secondReturn', Format(Ret));
        Observer.Observe('secondText', Txt2);
        Observer.Observe('eosAfter', Format(InS.EOS()));
        Observer.Expect('bytesWritten', '12 bytes, base64=aGVsbG8Ad5RybGQA');
        Observer.Expect('firstReturn', '6');
        Observer.Expect('firstText', 'hello');
        Observer.Expect('secondReturn', '6');
        Observer.Expect('secondText', 'wörld');
        Observer.Expect('eosAfter', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamRead_Text_OnWriteTextContent_NoTerminator()
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Txt: Text;
        Ret: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('abc');
        TempBlob.CreateInStream(InS);
        Ret := TryReadText(InS, Txt);
        Observer.Observe('tryReadText', Format(Ret));
        Observer.ObserveError('readTextWithoutTerminator');
        Observer.Observe('text', Txt);
        Observer.Observe('eos', Format(InS.EOS()));
        Observer.Expect('tryReadText', '1');
        Observer.Expect('readTextWithoutTerminator|text', '');
        Observer.Expect('readTextWithoutTerminator|code', '');
        Observer.Expect('text', 'abc');
        Observer.Expect('eos', 'Yes');
        Observer.Verify();
    end;

    local procedure TryReadText(var InS: InStream; var Txt: Text): Integer
    begin
        if not TryRead2(InS, Txt) then
            exit(-1);
        exit(1);
    end;

    [TryFunction]
    local procedure TryRead2(var InS: InStream; var Txt: Text)
    begin
        InS.Read(Txt);
    end;

    [Test]
    procedure InStreamRead_Text_ReturnValueIsLength()
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Txt: Text;
        Code10: Code[10];
        Observer: Codeunit "Probe Observer";
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.Write('abcdef');
        OutS.Write('toolongvalueforcode');
        TempBlob.CreateInStream(InS);
        Observer.Observe('returnText', Format(InS.Read(Txt)));
        Observer.Observe('text', Txt);
        Observer.Observe('tryCodeRead', Format(TryReadCode(InS, Code10)));
        Observer.ObserveError('codeTooShort');
        Observer.Observe('code', Code10);
        Observer.Expect('returnText', '7');
        Observer.Expect('text', 'abcdef');
        Observer.Expect('tryCodeRead', 'Yes');
        Observer.Expect('codeTooShort|text', '');
        Observer.Expect('codeTooShort|code', '');
        Observer.Expect('code', 'TOOLONGVAL');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadCode(var InS: InStream; var C: Code[10])
    begin
        InS.Read(C);
    end;
}
