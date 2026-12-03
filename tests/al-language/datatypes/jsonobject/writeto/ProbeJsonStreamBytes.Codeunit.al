// Probe: bytes JsonObject.WriteTo(OutStream) produces per stream encoding, JsonObject.ReadFrom(InStream) on streams with
// a byte order mark and a partial read, and InStream.Read(Text) on WriteText / Write(Text) content.
codeunit 69521 "Probe Json Stream Bytes"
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

    local procedure WriteJson(Enc: TextEncoding; Value: Text; var TempBlob: Codeunit "Temp Blob")
    var
        Obj: JsonObject;
        Out: OutStream;
    begin
        Obj.Add('a', Value);
        TempBlob.CreateOutStream(Out, Enc);
        Obj.WriteTo(Out);
    end;

    [Test]
    procedure WriteTo_OutStream_Utf8_Ascii()
    var
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
    begin
        WriteJson(TextEncoding::UTF8, 'x', TempBlob);
        Observer.Observe('utf8Ascii', BytesOf(TempBlob));
        Observer.Expect('utf8Ascii', '9 bytes, base64=eyJhIjoieCJ9');
        Observer.Verify();
    end;

    [Test]
    procedure WriteTo_OutStream_Utf8_NonAscii()
    var
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
    begin
        WriteJson(TextEncoding::UTF8, 'é€', TempBlob);
        Observer.Observe('utf8NonAscii', BytesOf(TempBlob));
        Observer.Expect('utf8NonAscii', '13 bytes, base64=eyJhIjoiw6nigqwifQ==');
        Observer.Verify();
    end;

    [Test]
    procedure WriteTo_OutStream_Utf16_AsciiAndNonAscii()
    var
        TempBlob: Codeunit "Temp Blob";
        Blob2: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
    begin
        WriteJson(TextEncoding::UTF16, 'x', TempBlob);
        Observer.Observe('utf16Ascii', BytesOf(TempBlob));
        WriteJson(TextEncoding::UTF16, 'é€', Blob2);
        Observer.Observe('utf16NonAscii', BytesOf(Blob2));
        Observer.Expect('utf16Ascii', '9 bytes, base64=eyJhIjoieCJ9');
        Observer.Expect('utf16NonAscii', '13 bytes, base64=eyJhIjoiw6nigqwifQ==');
        Observer.Verify();
    end;

    [Test]
    procedure WriteTo_OutStream_Windows_AsciiAndNonAscii()
    var
        TempBlob: Codeunit "Temp Blob";
        Blob2: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
    begin
        WriteJson(TextEncoding::Windows, 'x', TempBlob);
        Observer.Observe('windowsAscii', BytesOf(TempBlob));
        WriteJson(TextEncoding::Windows, 'é', Blob2);
        Observer.Observe('windowsNonAscii', BytesOf(Blob2));
        Observer.Expect('windowsAscii', '9 bytes, base64=eyJhIjoieCJ9');
        Observer.Expect('windowsNonAscii', '10 bytes, base64=eyJhIjoiw6kifQ==');
        Observer.Verify();
    end;

    [Test]
    procedure WriteTo_OutStream_MsDos_AsciiAndNonAscii()
    var
        TempBlob: Codeunit "Temp Blob";
        Blob2: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
    begin
        WriteJson(TextEncoding::MSDos, 'x', TempBlob);
        Observer.Observe('msdosAscii', BytesOf(TempBlob));
        WriteJson(TextEncoding::MSDos, 'é', Blob2);
        Observer.Observe('msdosNonAscii', BytesOf(Blob2));
        Observer.Expect('msdosAscii', '9 bytes, base64=eyJhIjoieCJ9');
        Observer.Expect('msdosNonAscii', '10 bytes, base64=eyJhIjoiw6kifQ==');
        Observer.Verify();
    end;
}
