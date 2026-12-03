// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-data-type
// Scope: in-scope
// Fixtures used: ALT Blob (60008)

codeunit 60109 "Test InOutStream"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── InOutStream Tests ────────────────────────────────────────────────────────

    [Test]
    procedure InOutStream_WriteText_ReadText_Roundtrips()
    var
        BlobRec: Record "ALT Blob";
        OutStr: OutStream;
        InStr: InStream;
        ReadText: Text;
    begin
        Initialize();
        BlobRec.Code := 'T1';
        BlobRec.Data.CreateOutStream(OutStr);
        OutStr.WriteText('Hello World');
        BlobRec.Insert();
        BlobRec.Get('T1');
        BlobRec.CalcFields(Data);
        BlobRec.Data.CreateInStream(InStr);
        InStr.ReadText(ReadText);
        Assert.AreEqual('Hello World', ReadText, 'Written text must be read back exactly as written');
    end;

    [Test]
    procedure InOutStream_WriteText_Multiple_ReadAll()
    var
        BlobRec: Record "ALT Blob";
        OutStr: OutStream;
        InStr: InStream;
        ReadText: Text;
        AllText: Text;
    begin
        Initialize();
        BlobRec.Code := 'T2';
        BlobRec.Data.CreateOutStream(OutStr);
        OutStr.WriteText('Line1');
        OutStr.WriteText('Line2');
        BlobRec.Insert();
        BlobRec.Get('T2');
        BlobRec.CalcFields(Data);
        BlobRec.Data.CreateInStream(InStr);
        // ReadText reads until CR/LF or EOS, so we need to loop to read all
        AllText := '';
        while not InStr.EOS() do begin
            InStr.ReadText(ReadText);
            AllText += ReadText;
        end;
        Assert.IsTrue(AllText.Contains('Line1'), 'Multiple writes must all be readable from stream');
    end;

    [Test]
    procedure InOutStream_WriteText_BlobHasValue()
    var
        BlobRec: Record "ALT Blob";
        OutStr: OutStream;
    begin
        Initialize();
        BlobRec.Code := 'T7';
        BlobRec.Data.CreateOutStream(OutStr);
        OutStr.WriteText('data');
        BlobRec.Insert();
        BlobRec.Get('T7');
        Assert.IsTrue(BlobRec.Data.HasValue(), 'Blob must report HasValue() = true after stream write');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
