// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-data-type
// Scope: in-scope
// Fixtures used: ALT Blob (60008)

codeunit 56821 "Test InOutStream General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure InOutStream_TextReadLine_ReadsOneLine()
    var
        BlobRec: Record "ALT Blob";
        OutStr: OutStream;
        InStr: InStream;
        Line: Text;
    begin
        Initialize();
        BlobRec.Code := 'T5';
        BlobRec.Data.CreateOutStream(OutStr);
        OutStr.WriteText('FirstLine');
        BlobRec.Insert();
        BlobRec.Get('T5');
        BlobRec.CalcFields(Data);
        BlobRec.Data.CreateInStream(InStr);
        InStr.ReadText(Line);
        // ReadText should read until CR/LF or EOS. Since WriteText adds CR/LF,
        // the result should be the text written.
        Assert.AreEqual('FirstLine', Line, 'ReadText() must return the text written to stream');
    end;

    [Test]
    procedure InOutStream_LongText_PreservesContent()
    var
        BlobRec: Record "ALT Blob";
        OutStr: OutStream;
        InStr: InStream;
        LongText: Text;
        ReadText: Text;
    begin
        Initialize();
        LongText := PadStr('', 200, 'X');
        BlobRec.Code := 'T6';
        BlobRec.Data.CreateOutStream(OutStr);
        OutStr.WriteText(LongText);
        BlobRec.Insert();
        BlobRec.Get('T6');
        BlobRec.CalcFields(Data);
        BlobRec.Data.CreateInStream(InStr);
        InStr.ReadText(ReadText);
        // Long text roundtrip: 200 character string should be preserved
        Assert.AreEqual(LongText, ReadText, 'Long text content must be preserved exactly in stream');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
