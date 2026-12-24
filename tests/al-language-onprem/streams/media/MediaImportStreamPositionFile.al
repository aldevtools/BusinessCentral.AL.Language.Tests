// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-method
// Scope: in-scope
// Fixtures used: self-contained table 61280, codeunit 61281
// Probe: aldevtools/BusinessCentral.AL.Runner#10777. The File InStream cells of MediaImportStreamPosition.al (File needs OnPrem).
// Facts (BC 27.5, 28.5): Media and MediaSet import a File InStream without moving it, for an import that succeeds and one that fails.
// BC 29: the failed imports are not asserted there, as in MediaImportStreamPosition.al.
// BC versions: 27, 28, 29

table 61280 "LT MSPF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 61281 "LT MSPF Position"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Png: Label 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGBgAAAABQABpfZFQAAAAABJRU5ErkJggg==', Locked = true;
        // the bytes of 'hello not a picture'
        NoPicture: Label 'aGVsbG8gbm90IGEgcGljdHVyZQ==', Locked = true;

    // Expect: a successful import of a File InStream leaves the position where it was.
    [Test]
    procedure ImportStream_FileSource_Success_KeepsPosition()
    begin
        FileImport(Png, 137, false, false, false);
        FileImport(Png, 137, true, false, false);
        FileImport(Png, 137, false, true, false);
        FileImport(Png, 137, true, true, false);
    end;

#if not BC29PLUS
    // Expect: a failed import of a File InStream leaves the position where it was.
    [Test]
    procedure ImportStream_FileSource_Failed_KeepsPosition()
    begin
        FileImport(NoPicture, 104, false, false, true);
        FileImport(NoPicture, 104, true, false, true);
        FileImport(NoPicture, 104, false, true, true);
        FileImport(NoPicture, 104, true, true, true);
    end;
#endif

    local procedure FileImport(Payload: Text; FirstByte: Integer; Skip: Boolean; IsSet: Boolean; Fails: Boolean)
    var
        Row: Record "LT MSPF Row";
        TempBlob: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        SourceFile: File;
        FileName: Text;
        OutS: OutStream;
        FileOut: OutStream;
        Copy: InStream;
        InS: InStream;
        Skipped: Byte;
        B: Byte;
        Got: Integer;
        Position: Integer;
        I: Integer;
        Id: Guid;
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        if Skip then
            OutS.WriteText('xxx');
        Base64.FromBase64(Payload, OutS);
        TempBlob.CreateInStream(Copy);
        SourceFile.CreateTempFile();
        FileName := SourceFile.Name;
        SourceFile.Close();
        SourceFile.Create(FileName);
        SourceFile.CreateOutStream(FileOut);
        CopyStream(FileOut, Copy);
        SourceFile.Close();
        SourceFile.Open(FileName);
        SourceFile.CreateInStream(InS);
        if Skip then
            for I := 1 to 3 do
                InS.Read(Skipped);
        Position := InS.Position;
        if IsSet then
            Id := Row.Pics.ImportStream(InS, 'd', 'image/png')
        else
            Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.AreEqual(Fails, IsNullGuid(Id), 'null id');
        Assert.AreEqual(Position, InS.Position, 'position');
        Assert.IsFalse(InS.EOS, 'EOS');
        InS.Read(B);
        Got := B;
        Assert.AreEqual(FirstByte, Got, 'next byte');
        SourceFile.Close();
        FILE.Erase(FileName);
    end;
}
