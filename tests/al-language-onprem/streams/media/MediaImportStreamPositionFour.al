// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-method
// Scope: in-scope (OnPrem app: the 4-argument ImportStream does not compile in the Cloud app, AL0126)
// Fixtures used: Assert (60021), table "LT MSP Row" (77654)
// Probe: aldevtools/BusinessCentral.AL.Runner#10777. The 4-argument cells of MediaImportStreamPosition.al (main app): where the
//        InStream stands after Media.ImportStream with a MIME type and a file name.
// Measured: BC 27.5 and 28.5 (standalone apps); the corpus CI legs run BC 27, 28 and 29.
// BC 29: the failed imports are not asserted there, for the reason given in MediaImportMimeValidation.al (Linux suspect).
// BC versions: 27, 28, 29

codeunit 98302 "LT MSP Position Four"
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

    // Expect: the 4-argument form imports a picture and leaves the position where it was, for any file name.
    [Test]
    procedure ImportStream_FourArguments_Success_KeepsPosition()
    var
        Row: Record "LT MSP Row";
    begin
        NewRow(Row);
        FourArgumentsImports(Png, 137, 'image/png', 'a.png');
        FourArgumentsImports(Png, 137, 'image/png', 'a.txt');
        FourArgumentsImports(Png, 137, 'image/png', '');
        FourArgumentsImports(Png, 137, 'image/png', 'a');
        FourArgumentsImports(Png, 137, 'image/png', 'a.jpg');
        FourArgumentsImports(Png, 137, 'image/png', 'C:\dir\a.png');
        FourArgumentsImports(NoPicture, 104, 'application/octet-stream', 'a.png');
        FourArgumentsImports(NoPicture, 104, 'text/plain', 'a.png');
    end;

    // Expect: without a MIME type, bytes that are no picture import under a name that is no picture name.
    [Test]
    procedure ImportStream_NoMimeType_NoPictureName_Imports()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        FourArgumentsImports(NoPicture, 104, '', 'a.txt');
        FourArgumentsImports(NoPicture, 104, '', '');
        FourArgumentsImports(NoPicture, 104, '', 'a.svg');
        FourArgumentsImports(NoPicture, 104, '', 'a.pdf');
        FourArgumentsImports(NoPicture, 104, '', 'png');
        FourArgumentsImports(NoPicture, 104, '', 'a.png.txt');
        FourArgumentsImports(NoPicture, 104, '', 'a.png ');
        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pic.ImportStream(InS, 'd', '');
        Assert.IsFalse(IsNullGuid(Id), '3 arguments, empty MIME type: imported');
        AssertNotMoved(InS, 4, 104, '3 arguments, empty MIME type');
    end;

#if not BC29PLUS
    // Expect: the 4-argument form checks the bytes under a picture MIME type, whatever the file name.
    [Test]
    procedure ImportStream_FourArguments_Failed_KeepsPosition()
    begin
        FourArgumentsFails('image/png', 'a.png');
        FourArgumentsFails('image/png', 'a.txt');
        FourArgumentsFails('image/png', '');
        FourArgumentsFails('image/png', 'a');
        FourArgumentsFails('image/png', 'a.jpg');
        FourArgumentsFails('image/png', 'C:\dir\a.png');
        FourArgumentsFails('image/jpeg', 'a.png');
        FourArgumentsFails('IMAGE/PNG', 'a.png');
    end;

    // Expect: without a MIME type a picture file name alone makes the bytes be checked.
    [Test]
    procedure ImportStream_NoMimeType_PictureName_Fails()
    begin
        FourArgumentsFails('', 'a.png');
        FourArgumentsFails('', 'b.png');
        FourArgumentsFails('', 'x.PNG');
        FourArgumentsFails('', 'a.jpg');
        FourArgumentsFails('', 'a.JPG');
        FourArgumentsFails('', 'a.jpeg');
        FourArgumentsFails('', 'a.jpe');
        FourArgumentsFails('', 'a.jfif');
        FourArgumentsFails('', 'a.gif');
        FourArgumentsFails('', 'a.bmp');
        FourArgumentsFails('', 'a.dib');
        FourArgumentsFails('', 'a.tif');
        FourArgumentsFails('', 'a.tiff');
        FourArgumentsFails('', 'a.webp');
        FourArgumentsFails('', 'a.ico');
        FourArgumentsFails('', 'a.emf');
        FourArgumentsFails('', 'a.wmf');
        FourArgumentsFails('', '.png');
        FourArgumentsFails('', 'a.txt.png');
        FourArgumentsFails('', 'C:\dir\a.png');
        FourArgumentsFails('', 'C:/dir/a.png');
    end;

    // Expect: the statement form of the 4-argument import raises and leaves the position where it was.
    [Test]
    procedure ImportStream_FourArguments_Failed_Statement_Raises()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, false);
        asserterror Row.Pic.ImportStream(InS, 'd', 'image/png', 'a.png');
        Assert.AreEqual('ImageLoadError:Argument', GetLastErrorCode(), 'error code');
        AssertNotMoved(InS, 1, 104, 'statement');
    end;
#endif

    local procedure FourArgumentsImports(Payload: Text; FirstByte: Integer; Mime: Text; FileName: Text)
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, Payload, true);
        Id := Row.Pic.ImportStream(InS, 'd', Mime, FileName);
        Assert.IsFalse(IsNullGuid(Id), StrSubstNo('%1 %2: imported', Mime, FileName));
        AssertNotMoved(InS, 4, FirstByte, StrSubstNo('%1 %2', Mime, FileName));
    end;

#if not BC29PLUS
    local procedure FourArgumentsFails(Mime: Text; FileName: Text)
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pic.ImportStream(InS, 'd', Mime, FileName);
        Assert.IsTrue(IsNullGuid(Id), StrSubstNo('%1 %2: failed', Mime, FileName));
        AssertNotMoved(InS, 4, 104, StrSubstNo('%1 %2', Mime, FileName));
    end;
#endif
}
