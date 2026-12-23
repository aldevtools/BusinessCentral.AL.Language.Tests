// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-method
// Scope: in-scope
// Fixtures used: self-contained table 77654, codeunit 77655
// Probe: aldevtools/BusinessCentral.AL.Runner#10777. Continues MediaImportMimeSignatures.al: where the InStream stands after
//        Media.ImportStream and MediaSet.ImportStream.
// Facts (BC 27.5, 28.5): the import never moves the InStream. Position and EOS are the same after it, for an import that succeeds
//        (used result and statement form) and for one that fails (used result and asserterror), for Media and MediaSet, with 2 and 3
//        arguments, for image/png and text/plain, for a Temp Blob, a Blob field and an HttpContent, unread and partly read. The next
//        read gets the byte at that position, and a second import gets the same bytes again.
// Measured: BC 27.5 and 28.5 (a standalone app, 68 cells each, same results); the corpus CI legs run BC 27, 28 and 29.
// BC 29: the failed imports are not asserted there, for the reason given in MediaImportMimeValidation.al (Linux suspect).
// BC versions: 27, 28, 29

table 77654 "LT MSP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pic2; Media) { }
        field(4; Pics; MediaSet) { }
        field(5; Src; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 77655 "LT MSP Position"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Png: Label 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGBgAAAABQABpfZFQAAAAABJRU5ErkJggg==', Locked = true;
        // the bytes of 'hello not a picture'
        NoPicture: Label 'aGVsbG8gbm90IGEgcGljdHVyZQ==', Locked = true;

    local procedure NewRow(var Row: Record "LT MSP Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Insert();
    end;

    // An InStream over 'xxx' (when Skip is true, and then read past it) followed by the payload.
    local procedure StreamOf(var TempBlob: Codeunit "Temp Blob"; var InS: InStream; Payload: Text; Skip: Boolean)
    var
        Base64: Codeunit "Base64 Convert";
        OutS: OutStream;
        Skipped: Byte;
        I: Integer;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        if Skip then
            OutS.WriteText('xxx');
        Base64.FromBase64(Payload, OutS);
        TempBlob.CreateInStream(InS);
        if Skip then
            for I := 1 to 3 do
                InS.Read(Skipped);
    end;

    // Position and EOS are what they were, and the next read gets the byte there.
    local procedure AssertNotMoved(var InS: InStream; Position: Integer; FirstByte: Integer; Cell: Text)
    var
        B: Byte;
        Got: Integer;
    begin
        Assert.AreEqual(Position, InS.Position, Cell + ': position');
        Assert.IsFalse(InS.EOS, Cell + ': EOS');
        InS.Read(B);
        Got := B;
        Assert.AreEqual(FirstByte, Got, Cell + ': next byte');
    end;

    // Expect: after a successful Media.ImportStream with 3 arguments the position is 1, or 4 for a partly read stream.
    [Test]
    procedure ImportStream_Success_UsedResult_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, Png, false);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'unread: imported');
        AssertNotMoved(InS, 1, 137, 'unread');

        StreamOf(TempBlob, InS, Png, true);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'partly read: imported');
        AssertNotMoved(InS, 4, 137, 'partly read');
    end;

    // Expect: the statement form leaves the position where it was.
    [Test]
    procedure ImportStream_Success_Statement_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, Png, false);
        Row.Pic.ImportStream(InS, 'd', 'image/png');
        AssertNotMoved(InS, 1, 137, 'unread');

        StreamOf(TempBlob, InS, Png, true);
        Row.Pic.ImportStream(InS, 'd', 'image/png');
        AssertNotMoved(InS, 4, 137, 'partly read');
    end;

    // Expect: MediaSet.ImportStream with 2 and 3 arguments, Media.ImportStream with 2 arguments and a text/plain import keep the position.
    [Test]
    procedure ImportStream_Success_OtherForms_KeepPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, Png, true);
        Id := Row.Pics.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'set, 3 arguments: imported');
        AssertNotMoved(InS, 4, 137, 'set, 3 arguments');

        StreamOf(TempBlob, InS, Png, true);
        Id := Row.Pics.ImportStream(InS, 'd');
        Assert.IsFalse(IsNullGuid(Id), 'set, 2 arguments: imported');
        AssertNotMoved(InS, 4, 137, 'set, 2 arguments');

        StreamOf(TempBlob, InS, Png, true);
        Id := Row.Pic.ImportStream(InS, 'd');
        Assert.IsFalse(IsNullGuid(Id), 'media, 2 arguments: imported');
        AssertNotMoved(InS, 4, 137, 'media, 2 arguments');

        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pic.ImportStream(InS, 'd', 'text/plain');
        Assert.IsFalse(IsNullGuid(Id), 'text/plain: imported');
        AssertNotMoved(InS, 4, 104, 'text/plain');
    end;

    // Expect: an InStream of a Blob field and one that HttpContent.ReadAs gave keep the position.
    [Test]
    procedure ImportStream_Success_OtherSources_KeepPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        Content: HttpContent;
        OutS: OutStream;
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        Row.Src.CreateOutStream(OutS);
        Base64.FromBase64(Png, OutS);
        Row.Modify();
        Row.CalcFields(Src);
        Row.Src.CreateInStream(InS);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'Blob field: imported');
        AssertNotMoved(InS, 1, 137, 'Blob field');

        StreamOf(TempBlob, InS, Png, false);
        Content.WriteFrom(InS);
        Content.ReadAs(InS);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'HttpContent: imported');
        AssertNotMoved(InS, 1, 137, 'HttpContent');
    end;

    // Expect: a second import of the same InStream stores the same 19 bytes as the first one.
    [Test]
    procedure ImportStream_Success_SecondImport_GetsTheSameBytes()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        Exported: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, false);
        Row.Pic.ImportStream(InS, 'd', 'text/plain');
        Row.Pic2.ImportStream(InS, 'd2', 'text/plain');
        Exported.CreateOutStream(OutS);
        Row.Pic2.ExportStream(OutS);
        Assert.AreEqual(19, Exported.Length(), 'bytes of the second import');
        AssertNotMoved(InS, 1, 104, 'after two imports');
    end;

#if not BC29PLUS
    // Expect: a failed import with a used result gives the null id and leaves the position where it was.
    [Test]
    procedure ImportStream_Failed_UsedResult_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, false);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsTrue(IsNullGuid(Id), 'media: failed');
        AssertNotMoved(InS, 1, 104, 'media');

        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pics.ImportStream(InS, 'd', 'image/png');
        Assert.IsTrue(IsNullGuid(Id), 'set: failed');
        AssertNotMoved(InS, 4, 104, 'set');
    end;

    // Expect: after asserterror on a failed import the position is where it was, and a text/plain import then gets all 19 bytes.
    [Test]
    procedure ImportStream_Failed_AssertError_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        Exported: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        NewRow(Row);
        Commit();
        StreamOf(TempBlob, InS, NoPicture, true);
        asserterror Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.AreEqual('ImageLoadError:Argument', GetLastErrorCode(), 'error code');
        Assert.AreEqual(4, InS.Position, 'position after asserterror');
        Row.Pic2.ImportStream(InS, 'd2', 'text/plain');
        Exported.CreateOutStream(OutS);
        Row.Pic2.ExportStream(OutS);
        Assert.AreEqual(19, Exported.Length(), 'bytes of the next import');
        AssertNotMoved(InS, 4, 104, 'after both imports');
    end;
#endif
}
