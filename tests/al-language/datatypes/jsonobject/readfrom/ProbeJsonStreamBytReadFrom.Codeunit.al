// Probe: bytes JsonObject.WriteTo(OutStream) produces per stream encoding, JsonObject.ReadFrom(InStream) on streams with
// a byte order mark and a partial read, and InStream.Read(Text) on WriteText / Write(Text) content.
codeunit 56810 "Probe Json Stream Byt ReadFrom"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReadFrom_InStream_WithBomAndWithout()
    var
        TempBlob: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        Obj: JsonObject;
        InS: InStream;
        OutS: OutStream;
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        // UTF-8 BOM + {"a":1}
        TempBlob.CreateOutStream(OutS);
        Base64.FromBase64('77u/eyJhIjoxfQ==', OutS);
        TempBlob.CreateInStream(InS);
        Ok := TryRead(Obj, InS);
        Observer.Observe('bomUtf8_ok', Format(Ok));
        if Ok then
            Observer.Observe('bomUtf8_text', Format(Obj))
        else
            Observer.ObserveError('bomUtf8');
        Clear(Obj);
        Clear(TempBlob);
        // no BOM
        TempBlob.CreateOutStream(OutS);
        Base64.FromBase64('eyJhIjoxfQ==', OutS);
        TempBlob.CreateInStream(InS);
        Ok := TryRead(Obj, InS);
        Observer.Observe('noBom_ok', Format(Ok));
        if Ok then
            Observer.Observe('noBom_text', Format(Obj))
        else
            Observer.ObserveError('noBom');
        Observer.Expect('bomUtf8_ok', 'Yes');
        Observer.Expect('bomUtf8_text', '{"a":1}');
        Observer.Expect('noBom_ok', 'Yes');
        Observer.Expect('noBom_text', '{"a":1}');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(var Obj: JsonObject; var InS: InStream)
    begin
        Obj.ReadFrom(InS);
    end;

    [Test]
    procedure ReadFrom_InStream_AfterPartialRead_ReadsTheRest()
    var
        TempBlob: Codeunit "Temp Blob";
        Obj: JsonObject;
        InS: InStream;
        OutS: OutStream;
        Skipped: Text[1];
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('{"a":2}');
        TempBlob.CreateInStream(InS);
        InS.Read(Skipped, 1);
        Observer.Observe('skippedChar', Skipped);
        Ok := TryRead(Obj, InS);
        Observer.Observe('restParses', Format(Ok));
        if not Ok then
            Observer.ObserveError('restOfStream');
        Observer.Observe('positionAfter', Format(InS.Length() - 0));
        Observer.Expect('skippedChar', '{');
        Observer.Expect('restParses', 'No');
        Observer.Expect('restOfStream|text', 'JSON tokens of type ''String'' are not supported by this implementation.');
        Observer.Expect('restOfStream|code', 'InvalidJsonType');
        Observer.Expect('positionAfter', '7');
        Observer.Verify();
    end;
}
